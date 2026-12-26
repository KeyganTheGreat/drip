// Drip's window icon on Windows. Blood's pkg/ui registers its window class without an icon, so
// the title bar and Alt-Tab show the generic one; this gives every window of this process the
// icon embedded in the .exe (rcedit puts assets/drip.ico there). A no-op elsewhere: Linux uses
// the .desktop file's icon and macOS the app bundle's.
#include <stdint.h>
#ifdef _WIN32
#include <windows.h>
#include <wchar.h>

static BOOL CALLBACK drip_first_icon(HMODULE m, LPCWSTR type, LPWSTR name, LONG_PTR out) {
    (void)m; (void)type;
    // Only numeric ids are kept: a string name is only valid during the enumeration.
    if (IS_INTRESOURCE(name)) { *(LPCWSTR *)out = name; return FALSE; }
    return TRUE;
}

static BOOL CALLBACK drip_set_icon(HWND w, LPARAM lp) {
    DWORD pid = 0;
    GetWindowThreadProcessId(w, &pid);
    if (pid != GetCurrentProcessId()) return TRUE;
    wchar_t cls[64];
    if (GetClassNameW(w, cls, 64) == 0 || wcscmp(cls, L"BloodUiWindowClass") != 0) return TRUE;
    HICON *ic = (HICON *)lp;
    if (ic[0]) SendMessageW(w, WM_SETICON, ICON_BIG, (LPARAM)ic[0]);
    if (ic[1]) SendMessageW(w, WM_SETICON, ICON_SMALL, (LPARAM)ic[1]);
    return TRUE;
}

uint64_t drip_win_set_icon(void) {
    HMODULE m = GetModuleHandleW(NULL);
    LPCWSTR name = MAKEINTRESOURCEW(1);
    EnumResourceNamesW(m, MAKEINTRESOURCEW(14) /* RT_GROUP_ICON */, drip_first_icon, (LONG_PTR)&name);
    HICON ic[2];
    ic[0] = (HICON)LoadImageW(m, name, IMAGE_ICON, GetSystemMetrics(SM_CXICON), GetSystemMetrics(SM_CYICON), 0);
    ic[1] = (HICON)LoadImageW(m, name, IMAGE_ICON, GetSystemMetrics(SM_CXSMICON), GetSystemMetrics(SM_CYSMICON), 0);
    if (!ic[0] && !ic[1]) return 0;
    EnumWindows(drip_set_icon, (LPARAM)ic);
    return 1;
}
#else
uint64_t drip_win_set_icon(void) { return 0; }
#endif
