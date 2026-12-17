Name:           libvpx9-compat
Version:        1.14.0
Release:        1.local
Summary:        libvpx 9 runtime compatibility library for i486
License:        BSD-3-Clause
Group:          System/Libraries
AutoReqProv:    no
Provides:       libvpx.so.9

%description
Versioned libvpx 9 runtime library required by the prebuilt i486 QtWebEngine package.

%prep
%build
%install
mkdir -p %{buildroot}/usr/lib
cp -a %{_sourcedir}/usr/lib/libvpx.so.9* %{buildroot}/usr/lib/

%files
/usr/lib/libvpx.so.9*
