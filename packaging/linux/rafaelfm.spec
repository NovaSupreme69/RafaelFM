%global debug_package %{nil}
%{!?rfver:%global rfver 1.3.5~beta.2}

Name:           rafaelfm
Version:        %{rfver}
Release:        1%{?dist}
Summary:        Fast native file manager with working Linux drag and drop
License:        MIT
URL:            https://github.com/NovaSupreme69/RafaelFM
Source0:        rustyfiles
Source1:        rafaelfm.desktop
Source2:        rafaelfm.png
Source3:        rafaelfm.svg
Source4:        copyright
Source5:        README.md
Source6:        CREDITS.md
Source7:        THIRD-PARTY-NOTICES.md
Source8:        LICENSE

# The binaries are built beforehand for the machine that runs rpmbuild, so the package takes its architecture (issue 3943)
ExclusiveArch:  x86_64 aarch64
# Loaded at run time, so rpm does not find them by itself: the Vulkan loader and Wayland/EGL for drawing,
# and a font (with none at all the window cannot start). File and font() names work on Fedora and openSUSE.
Requires:       libvulkan.so.1()(64bit)
Requires:       libwayland-client.so.0()(64bit)
Requires:       libwayland-egl.so.1()(64bit)
Requires:       libEGL.so.1()(64bit)
Requires:       fontconfig
Requires:       font(dejavusans)
Recommends:     (mesa-vulkan-drivers or libvulkan_intel or libvulkan_radeon or libvulkan_lvp)
Recommends:     /usr/bin/gio
Recommends:     /usr/bin/xdg-open

%description
RafaelFM is an independent project built on the open-source RustyFiles
codebase: a fast, native file manager with tabs, dual panes, archives that
open like folders, previews and working Linux internal drag and drop.

%prep
%build

%install
rm -rf %{buildroot}
install -d %{buildroot}%{_bindir}
install -m 0755 %{SOURCE0} %{buildroot}%{_bindir}/rustyfiles
ln -s rustyfiles %{buildroot}%{_bindir}/rafaelfm
install -d %{buildroot}%{_datadir}/applications
install -m 0644 %{SOURCE1} %{buildroot}%{_datadir}/applications/rafaelfm.desktop
install -d %{buildroot}%{_datadir}/icons/hicolor/256x256/apps
install -m 0644 %{SOURCE2} %{buildroot}%{_datadir}/icons/hicolor/256x256/apps/rafaelfm.png
install -d %{buildroot}%{_datadir}/icons/hicolor/scalable/apps
install -m 0644 %{SOURCE3} %{buildroot}%{_datadir}/icons/hicolor/scalable/apps/rafaelfm.svg
install -d %{buildroot}%{_datadir}/doc/rafaelfm
install -m 0644 %{SOURCE4} %{buildroot}%{_datadir}/doc/rafaelfm/copyright
install -m 0644 %{SOURCE5} %{buildroot}%{_datadir}/doc/rafaelfm/README.md
install -m 0644 %{SOURCE6} %{buildroot}%{_datadir}/doc/rafaelfm/CREDITS.md
install -m 0644 %{SOURCE7} %{buildroot}%{_datadir}/doc/rafaelfm/THIRD-PARTY-NOTICES.md
install -m 0644 %{SOURCE8} %{buildroot}%{_datadir}/doc/rafaelfm/LICENSE

%files
%{_bindir}/rustyfiles
%{_bindir}/rafaelfm
%{_datadir}/applications/rafaelfm.desktop
%{_datadir}/icons/hicolor/256x256/apps/rafaelfm.png
%{_datadir}/icons/hicolor/scalable/apps/rafaelfm.svg
%{_datadir}/doc/rafaelfm/copyright
%{_datadir}/doc/rafaelfm/README.md
%{_datadir}/doc/rafaelfm/CREDITS.md
%{_datadir}/doc/rafaelfm/THIRD-PARTY-NOTICES.md
%{_datadir}/doc/rafaelfm/LICENSE

%changelog
* Tue Dec 29 2026 NovaSupreme69 <183091670+NovaSupreme69@users.noreply.github.com> - 1.3.5~beta.2-1
- RafaelFM package
