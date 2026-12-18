Name:           icu70-compat
Version:        73.2
Release:        2.local
Summary:        ICU 70 SONAME compatibility libraries for i486
License:        Unicode-3.0
Group:          System/Libraries
AutoReqProv:    no
Provides:       libicudata.so.70
Provides:       libicuuc.so.70
Provides:       libicui18n.so.70
Provides:       libicuio.so.70
Provides:       libicutest.so.70
Provides:       libicutu.so.70

%description
ICU 73 runtime libraries exposed with ICU 70 SONAMEs for prebuilt i486 QtWebEngine applications.

%prep
%build
%install
mkdir -p %{buildroot}/usr/lib
cp -a /tmp/icu70-compat73/usr/lib/libicu* %{buildroot}/usr/lib/

%files
/usr/lib/libicudata.so.70*
/usr/lib/libicuuc.so.70*
/usr/lib/libicui18n.so.70*
/usr/lib/libicuio.so.70*
/usr/lib/libicutest.so.70*
/usr/lib/libicutu.so.70*
