Name:           mc-recup-inventaire
Version:        1.1.0
Release:        1%{?dist}
Summary:        Get your inventory back from a Minecraft server backup
License:        MIT
URL:            https://github.com/glime32/mc-recup-inventaire
Source0:        %{url}/releases/download/v%{version}/%{name}-%{version}.tar.gz
BuildArch:      noarch

BuildRequires:  python3-devel
BuildRequires:  python3-pip
BuildRequires:  python3-setuptools
BuildRequires:  python3-wheel
%if 0%{?suse_version}
BuildRequires:  python-rpm-macros
%else
BuildRequires:  pyproject-rpm-macros
%endif

%description
Finds your player files in a server backup and puts them back into a
singleplayer copy of the world.

%prep
%autosetup

%build
%pyproject_wheel

%install
%pyproject_install

%check
python3 tests.py

%files
%license LICENSE
%doc README.md README.fr.md
%{_bindir}/mc-recup-inventaire
%{python3_sitelib}/recup_inventaire.py
%{python3_sitelib}/__pycache__/recup_inventaire.*
%{python3_sitelib}/mc_recup_inventaire-%{version}.dist-info/

%changelog
* Sat Jan 02 2027 glime32 <205535516+glime32@users.noreply.github.com> - 1.1.0-1
- First package
