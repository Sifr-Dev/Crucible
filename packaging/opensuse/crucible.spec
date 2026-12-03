%{!?_javadir:%global _javadir %{_prefix}/share/java}
%{!?_docdir:%global _docdir %{_prefix}/share/doc}

Name:           sifr-crucible
Version:        0.2.0
Release:        0
Summary:        Deterministic local build orchestration for polyglot projects
License:        MIT
Group:          Development/Tools/Building
URL:            https://github.com/Sifr-Dev/Crucible
Source0:        %{name}-%{version}.tar.gz
BuildArch:      noarch
BuildRequires:  maven
BuildRequires:  java-25-openjdk-devel
Requires:       java-25-openjdk-headless

%description
Crucible is a command line tool for repositories that already build with real
toolchains and want ordering, parallelism and cache decisions in one declared
place. A target names its recipe, working directory, inputs, outputs,
environment allowlist, timeout and dependencies.

Crucible fingerprints that declaration, schedules independent targets in
parallel, invokes the installed compilers and build tools, and restores only
successful outputs whose fingerprint still matches. The graph stays explicit,
the tools stay the ones the project already uses, and a second run is a cache
decision rather than a guess.

The package provides the plan, run, graph and why commands, adapters for cmake,
ninja, cargo, zig, go, gradle, maven, dotnet, uv, node, dart and arbitrary
argv, and a local content-addressed output cache.

%prep
%setup -q

%build
mvn -B -DskipTests package

%install
install -d %{buildroot}%{_javadir}/crucible
install -m 0644 target/sifr-crucible.jar \
    %{buildroot}%{_javadir}/crucible/sifr-crucible.jar
install -d %{buildroot}%{_bindir}
install -m 0755 bin/sifr-crucible %{buildroot}%{_bindir}/sifr-crucible

%files
%defattr(-,root,root,-)
%dir %{_javadir}/crucible
%{_javadir}/crucible/sifr-crucible.jar
%{_bindir}/sifr-crucible
%doc README.md CHANGELOG.md
%license LICENSE

%changelog
* Thu Dec 03 2026 Mohamed Salahy <264395179+mohamedsalahi@users.noreply.github.com> - 0.2.0-0
- Rebuild from the v0.2.0 tag.
