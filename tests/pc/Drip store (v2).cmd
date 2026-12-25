@echo off
rem Drip PC test: open the store window on app list v2 (newer btree).
rem Uses only the drip-test folder; nothing else on the PC is touched.
set "DRIP_HOME=%~dp0home"
set "DRIP_BIN=%~dp0bin"
set "DRIP_INDEX_URL=file://C:/Users/Keygan/drip-test/v2/index.json"
start "" "%~dp0drip-store.exe"
