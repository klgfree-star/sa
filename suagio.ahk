#Requires AutoHotkey v2.0
; ---1. ĐOẠN CODE TỰ ĐỘNG NÂNG QUYỀN ADMIN ---
full_command_line := DllCall("GetCommandLine", "str")
if not (A_IsAdmin or RegExMatch(full_command_line, " /restart(?!\S)")) {
    try {
        if A_IsCompiled
            Run '*RunAs "' A_ScriptFullPath '" /restart'
        else
            Run '*RunAs "' A_AhkPath '" /restart "' A_ScriptFullPath '"'
    }
    ExitApp
}
; -----------------------------------------
!x::{
winTitle := "emrHIS - Sửa Phiếu" ; Thay tên file exe của bạn vào đây
Loop {
WinWaitActive winTitle
; --- 2. ĐỌC GIỜ VÀ PHÚT TỪ FILE INI ---
gio := IniRead("setting.ini", "sua", "gio", "8")
phut:= IniRead("setting.ini", "sua", "phut", "0")
nguoi:= IniRead("setting.ini", "sua", "nguoi", "0")
; Hàm tìm control dựa vào tọa độ Client và kích thước
FindControlByPos(win, targetX, targetY, targetW, targetH, tolerance := 5) {
    for hwnd in WinGetControlsHwnd(win) {
        ControlGetPos &x, &y, &w, &h, hwnd
        ; So sánh sai số cho phép (mặc định +- 5 pixel)
        if (Abs(x - targetX) <= tolerance && Abs(y - targetY) <= tolerance
         && Abs(w - targetW) <= tolerance && Abs(h - targetH) <= tolerance) {
            return hwnd ; Trả về mã định danh duy nhất (HWND) của control
        }
    }
    return 0
}

; Tìm đúng ô có Client x=165, y=34, w=176, h=23
tgth := FindControlByPos(winTitle, 165, 34, 176, 23)
tgkq := FindControlByPos(winTitle, 165, 59, 176, 23)
ngth := FindControlByPos(winTitle, 165, 84, 298, 23)

if (tgth) {
    ControlClick tgth, , , , , "x30 y10"
    Sleep 100 ; Chờ 0.1 giây để control nhận focus ổn định
    Send gio
    Sleep 100
	Send "{Right}"
	Sleep 100
	Send phut
	Sleep 100

} else {
    MsgBox "Không tìm thấy ô nhập ngày giờ!"
}


if (tgkq) {
    ControlClick tgkq, , , , , "x30 y10"
    Sleep 100 ; Chờ 0.1 giây để control nhận focus ổn định
    Send gio
    Sleep 100
	Send "{Right}"
	Sleep 100
	Send phut+1
	Sleep 100

} else {
    MsgBox "Không tìm thấy ô nhập ngày giờ!"
}

if (ngth) {
    ControlClick ngth
    Sleep 100
    Send "^a"          ; Bấm Ctrl + A để bôi đen toàn bộ chữ cũ
    Sleep 50
    SendText nguoi   ; Dùng SendText thay cho Send để gõ tiếng Việt có dấu chuẩn 100%
	Sleep 100
} else {
    MsgBox "Không tìm thấy ô nhập tên!"
}
ControlClick "Lưu", winTitle
Sleep 500
maloi:= WinGetTitle("A")
;nếu lỗi trùng giờ thì đóng cảnh báo và thêm 2 phút
if InStr(maloi, "emrHIS - Cảnh Báo") {
    ControlClick "Không","emrHIS - Cảnh Báo"
    WinWait "emrHIS - Thông Báo"
    ControlClick "Đồng Ý", "emrHIS - Thông Báo"
    if (phut = 28 || phut = 58) {
    MsgBox "Hết giờ"
    break
    } else
      IniWrite(phut+2, "setting.ini", "sua", "phut")
    }
;nếu không lỗi thì thêm 2 phút và tổng +1
else if InStr(maloi, "PMQL BỆNH VIỆN") {
      tong := IniRead("setting.ini", "may", "tong", "0")
      IniWrite(tong+1, "setting.ini", "may", "tong")
; chọn máy siêu âm khác khi tổng >=40
if (tong >=40){
      WinWaitActive "ahk_exe emrHIS.exe"
; 1. Tìm đúng bảng danh sách SysListView32 (không phụ thuộc độ phân giải hay màn hình)
    listCtrl := 0
    for hwnd in WinGetControlsHwnd("ahk_exe emrHIS.exe") {
    if InStr(ControlGetClassNN(hwnd), "SysListView32") {
        listCtrl := hwnd
        break
    }
}
; 2. Click chuột phải vào dòng đầu tiên trong bảng
    if (listCtrl) {
    ; Tọa độ "x50 y35" tính từ góc trên-trái của bảng (né thanh tiêu đề cột cao ~25px, trúng ngay dòng 1)
    ControlClick listCtrl, , , "Right", 1, "x50 y35"
    Sleep 100
    Send "{Down 6}"
    Sleep 100
    Send "{Enter}"
    WinWaitActive "emrHIS - Chọn Máy Thực Hiện Cận Lâm Sàng"
    Send "Sonomed"
    Sleep 100
    Send "{Enter}"
} else {
    MsgBox "Không tìm thấy bảng danh sách!"
}
}
      if (phut = 28 || phut = 58) {
      MsgBox "Hết giờ"
      break
    } else {
      IniWrite(phut+2, "setting.ini", "sua", "phut")
      break
    }
 } else {
   MsgBox "lỗi khác"
   break
 }
}
}