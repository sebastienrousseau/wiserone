# SPDX-FileCopyrightText: 2024-2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT

Name:           wiserone
Version:        0.0.25
Release:        1%{?dist}
Summary:        Daily quote CLI and pure-Rust HTML renderer matching wiserone.com
License:        Apache-2.0 OR MIT
URL:            https://wiserone.com
Source0:        https://github.com/sebastienrousseau/%{name}/archive/refs/tags/v%{version}.tar.gz

BuildRequires:  cargo
BuildRequires:  rust >= 1.89.0

%description
Wiserone loads the canonical quote pool mirrored from wiserone.com, selects
the daily quote by UTC proleptic Gregorian ordinal (or a random quote or the
full pool), and renders WCAG 2.2 AAA HTML pages and sitemap.xml with strict
zero-unsafe Rust guarantees.

%prep
%autosetup

%build
cargo build --locked --release --bin %{name}

%install
make -f GNUmakefile PREFIX=%{_prefix} DESTDIR=%{buildroot} install

%check
cargo test --locked

%files
%license LICENSE-APACHE LICENSE-MIT
%doc README.md CHANGELOG.md
%{_bindir}/%{name}
%{_mandir}/man1/%{name}*.1*
%{_datadir}/bash-completion/completions/%{name}
%{_datadir}/zsh/site-functions/_%{name}
%{_datadir}/fish/vendor_completions.d/%{name}.fish
