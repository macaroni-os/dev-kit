# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit go-module

DESCRIPTION="OpenTofu is an OSS tool for building, changing, and versioning infrastructure safely and efficiently"
HOMEPAGE="https://opentofu.org/"
SRC_URI="
https://api.github.com/repos/opentofu/opentofu/tarball/v1.13.12 -> opentofu-1.13.12-a8c66aa.tar.gz
mirror://macaroni/opentofu-1.13.12-mark-go-bundle-a8c66aa.tar.xz -> opentofu-1.13.12-mark-go-bundle-a8c66aa.tar.xz"
LICENSE="Apache-2.0 BSD BSD-2 MPL-2.0 MIT ISC"
SLOT="0"
KEYWORDS="*"
DOCS=(
	README.md
	CHANGELOG.md
)
BDEPEND="dev-lang/go
"

post_src_unpack() {
	mv opentofu-opentofu-* ${S}
}
src_compile() {
	export CGO_ENABLED=0
	go build -x -v -ldflags="-X github.com/opentofu/opentofu/version.dev=no" ./cmd/tofu || die
}
src_install() {
	dobin tofu
	einstalldocs
}
pkg_postinst() {
	einfo "If you would like to install shell completions please run:"
	einfo "    tofu -install-autocomplete"
}


# vim: filetype=ebuild
