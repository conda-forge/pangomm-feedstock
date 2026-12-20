setlocal EnableExtensions EnableDelayedExpansion
@echo on

:: set pkg-config path so that host deps can be found
set "PKG_CONFIG_PATH=%LIBRARY_LIB%\pkgconfig;%LIBRARY_PREFIX%\share\pkgconfig"

:: glibmm-2.4 2.66.3 was built with VS 2019 and names its libraries -vc142-,
:: while this build (VS 2022) looks for -vc143-; the toolsets share their ABI.
:: Offer the import library under that name, outside the prefix, until
:: glibmm-2.4 is rebuilt with VS 2022 (conda-forge/glibmm-feedstock#47).
if not exist "%LIBRARY_LIB%\glibmm_generate_extra_defs-vc143-2.4.lib" (
  mkdir "%SRC_DIR%\vc143-compat"
  copy "%LIBRARY_LIB%\glibmm_generate_extra_defs-vc142-2.4.lib" "%SRC_DIR%\vc143-compat\glibmm_generate_extra_defs-vc143-2.4.lib"
  if errorlevel 1 exit 1
  set "LIB=%SRC_DIR%\vc143-compat;%LIB%"
)

:: meson options
set ^"MESON_OPTIONS=^
  --prefix="%LIBRARY_PREFIX%" ^
  --wrap-mode=nofallback ^
  --buildtype=release ^
  --backend=ninja ^
 ^"

:: configure build using meson
meson setup builddir !MESON_OPTIONS!
if errorlevel 1 exit 1

:: print results of build configuration
meson configure builddir
if errorlevel 1 exit 1

ninja -v -C builddir -j %CPU_COUNT%
if errorlevel 1 exit 1

ninja -v -C builddir test -j %CPU_COUNT%
if errorlevel 1 exit 1

ninja -C builddir install -j %CPU_COUNT%
if errorlevel 1 exit 1
