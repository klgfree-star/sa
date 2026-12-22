#Requires AutoHotkey v2.0
#SingleInstance Force

; --- 1. ĐOẠN CODE TỰ ĐỘNG NÂNG QUYỀN ADMIN ---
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
; =====================================================================
; --- 2. KHỞI TẠO GIAO DIỆN (GUI) & KHAY HỆ THỐNG (TRAY) ---
; =====================================================================
iniFile := A_ScriptDir "\setting.ini"
lastModTime := ""

; Cấu hình menu khay hệ thống (Tray)
A_IconTip := "Quản lý cấu hình Sửa Giờ"
A_TrayMenu.Delete() ; Xóa menu mặc định rườm rà
A_TrayMenu.Add("Mở giao diện", (*) => myGui.Show())
A_TrayMenu.Add("Tạm dừng / Tiếp tục", (*) => Pause(-1))
A_TrayMenu.Add() ; Đường kẻ ngang
A_TrayMenu.Add("Thoát hẳn", (*) => ExitApp())
A_TrayMenu.Default := "Mở giao diện" ; Click đúp vào icon dưới khay sẽ mở lại GUI
A_TrayMenu.ClickCount := 1 ; Đổi thành 1 để chỉ cần click chuột trái 1 lần là hiện GUI

myGui := Gui("+AlwaysOnTop", "Quản lý cấu hình Sửa Giờ")

; Nhóm Thông tin sửa
myGui.SetFont("s10 Bold", "Segoe UI")
myGui.Add("Text", "w260", "--- THÔNG TIN SỬA ---")

myGui.SetFont("s10 Norm", "Segoe UI")
myGui.Add("Text", "w65 y+10", "Giờ:")
edtGio := myGui.Add("Edit", "w185 x+10 yp-3")

myGui.Add("Text", "w65 xm y+12", "Phút:")
edtPhut := myGui.Add("Edit", "w185 x+10 yp-3")

myGui.Add("Text", "w65 xm y+12", "Người:")
edtNguoi := myGui.Add("Edit", "w185 x+10 yp-3")

; Nhóm Thông tin máy
myGui.SetFont("s10 Bold", "Segoe UI")
myGui.Add("Text", "w260 xm y+18", "--- THÔNG TIN MÁY ---")

myGui.SetFont("s10 Norm", "Segoe UI")
myGui.Add("Text", "w65 y+10", "Tổng máy:")
edtTong := myGui.Add("Edit", "w185 x+10 yp-3")

btnLuu := myGui.Add("Button", "w260 xm y+20 Default", "Lưu thay đổi vào INI")
btnLuu.OnEvent("Click", LuuDuLieu)

; Sự kiện khi bấm nút thu nhỏ (_) -> Ẩn cửa sổ xuống Tray
myGui.OnEvent("Size", XuLyThuNho)
; Sự kiện khi bấm nút đóng (X) -> Thoát script (Nếu muốn bấm X cũng ẩn xuống Tray thì đổi ExitApp() thành myGui.Hide())
myGui.OnEvent("Close", (*) => ExitApp())

myGui.Show("x10 y10")

CapNhatDuLieu()
SetTimer(KiemTraThayDoiFile, 500)


; =====================================================================
; --- 3. PHÍM TẮT & LOGIC CHÍNH CỦA BẠN (ALT + X) ---
; =====================================================================
!x::{
    global iniFile
    winTitle := "emrHIS - Sửa Phiếu" ; Thay tên file exe của bạn vào đây
    Loop {
        WinWaitActive winTitle
        ; --- ĐỌC GIỜ VÀ PHÚT TỪ FILE INI ---
        gio   := IniRead(iniFile, "sua", "gio", "8")
        phut  := IniRead(iniFile, "sua", "phut", "0")
        nguoi := IniRead(iniFile, "sua", "nguoi", "0")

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
        maloi := WinGetTitle("A")

        ; Nếu lỗi trùng giờ thì đóng cảnh báo và thêm 2 phút
        if InStr(maloi, "emrHIS - Cảnh Báo") {
            ControlClick "Không", "emrHIS - Cảnh Báo"
            WinWait "emrHIS - Thông Báo"
            ControlClick "Đồng Ý", "emrHIS - Thông Báo"
            if (phut = 28 || phut = 58) {
                MsgBox "Hết giờ"
                break
            } else {
                IniWrite(phut+2, iniFile, "sua", "phut")
            }
        }
        ; Nếu không lỗi thì thêm 2 phút và tổng +1
        else if InStr(maloi, "PMQL BỆNH VIỆN") {
            tong := IniRead(iniFile, "may", "tong", "0")
            IniWrite(tong+1, iniFile, "may", "tong")

            ; Chọn máy siêu âm khác khi tổng >= 40
            if (tong >= 40) {
                WinWaitActive "ahk_exe emrHIS.exe"
                ; 1. Tìm đúng bảng danh sách SysListView32
                listCtrl := 0
                for hwnd in WinGetControlsHwnd("ahk_exe emrHIS.exe") {
                    if InStr(ControlGetClassNN(hwnd), "SysListView32") {
                        listCtrl := hwnd
                        break
                    }
                }
                ; 2. Click chuột phải vào dòng đầu tiên trong bảng
                if (listCtrl) {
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
                IniWrite(phut+2, iniFile, "sua", "phut")
                break
            }
        } else {
            break
        }
    }
}

; =====================================================================
; --- 4. CÁC HÀM HỖ TRỢ (ĐẶT Ở CUỐI FILE) ---
; =====================================================================
FindControlByPos(win, targetX, targetY, targetW, targetH, tolerance := 5) {
    for hwnd in WinGetControlsHwnd(win) {
        ControlGetPos &x, &y, &w, &h, hwnd
        if (Abs(x - targetX) <= tolerance && Abs(y - targetY) <= tolerance
         && Abs(w - targetW) <= tolerance && Abs(h - targetH) <= tolerance) {
            return hwnd
        }
    }
    return 0
}

KiemTraThayDoiFile() {
    global iniFile, lastModTime, myGui
    if !FileExist(iniFile)
        return

    ; Không cập nhật đè nếu bạn đang bấm chuột gõ chữ trong ô nhập liệu
    if (WinActive(myGui.Hwnd) && myGui.FocusedCtrl is Gui.Edit)
        return

    currentModTime := FileGetTime(iniFile, "M")
    if (currentModTime != lastModTime) {
        lastModTime := currentModTime
        CapNhatDuLieu()
    }
}

CapNhatDuLieu() {
    global iniFile, edtGio, edtPhut, edtNguoi, edtTong
    edtGio.Value   := IniRead(iniFile, "sua", "gio", "8")
    edtPhut.Value  := IniRead(iniFile, "sua", "phut", "0")
    edtNguoi.Value := IniRead(iniFile, "sua", "nguoi", "0")
    edtTong.Value  := IniRead(iniFile, "may", "tong", "0")
}

LuuDuLieu(*) {
    global iniFile, lastModTime, edtGio, edtPhut, edtNguoi, edtTong
    IniWrite(edtGio.Value,   iniFile, "sua", "gio")
    IniWrite(edtPhut.Value,  iniFile, "sua", "phut")
    IniWrite(edtNguoi.Value, iniFile, "sua", "nguoi")
    IniWrite(edtTong.Value,  iniFile, "may", "tong")

    lastModTime := FileGetTime(iniFile, "M")
    ToolTip("Đã lưu cấu hình thành công!")
    SetTimer(() => ToolTip(), -1500)
}
XuLyThuNho(thisGui, minMax, width, height) {
    ; minMax = -1 nghĩa là người dùng vừa bấm nút Minimize (_)
    if (minMax = -1) {
        thisGui.Hide()
        TrayTip("Ứng dụng đã thu nhỏ xuống khay hệ thống. Click vào biểu tượng để mở lại.", "Sửa Giờ", 1)
    }
}

