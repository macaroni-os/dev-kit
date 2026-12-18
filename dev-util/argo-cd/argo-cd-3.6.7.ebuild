# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit go-module systemd user

DESCRIPTION="Declarative GitOps continuous delivery tool for Kubernetes"
HOMEPAGE="https://argo-cd.readthedocs.io/ https://github.com/argoproj/argo-cd"
SRC_URI="
https://api.github.com/repos/argoproj/argo-cd/tarball/v3.6.7 -> argo-cd-3.6.7-803c55c.tar.gz
mirror://macaroni/argo-cd-3.6.7-mark-go-bundle-803c55c.tar.xz -> argo-cd-3.6.7-mark-go-bundle-803c55c.tar.xz"
LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="*"
DOCS=(
	README.md
)
IUSE="systemd"
RESTRICT="network-sandbox"
BDEPEND="dev-lang/go
	dev-util/pnpm-bin
	dev-vcs/git
	net-libs/nodejs
	
"
RDEPEND="dev-vcs/git
	
"

post_src_unpack() {
	mv argoproj-argo-cd-* ${S}
}
pkg_setup() {
	# Static ids from macaroni-commons packages/entities/groups.yaml
	enewgroup argocd 550
	enewuser argocd 550 -1 /var/lib/argocd argocd
}
src_compile() {
	export HOME="${T}/home"
	export PNPM_HOME="${T}/pnpm-store"
	mkdir -p "${HOME}" "${PNPM_HOME}" || die
	pushd ui >/dev/null || die
	# The lockfile pins pnpm 12; the release branches also carry the
	# 10.x line, whose self-management would try to switch versions.
	echo "manage-package-manager-versions=false" > .npmrc || die
	pnpm install --frozen-lockfile || die
	pnpm build || die
	popd >/dev/null || die

	# Portage LDFLAGS are not Go linker flags: keep the upstream
	# Makefile's own ldflags instead of appending them.
	unset LDFLAGS
	GIT_COMMIT="803c55c4f03d8800ec228b9c24dd302c23df2ec1" \
	GIT_TAG="v3.6.7" \
	GIT_TREE_STATE="clean" \
	emake argocd-all
}
src_install() {
	dobin dist/argocd
	local component
	for component in server repo-server cmp-server application-controller dex notifications applicationset-controller k8s-auth commit-server ; do
		dosym argocd "/usr/bin/argocd-${component}"
	done
	einstalldocs

	newconfd "${FILESDIR}/argocd-server.confd" argocd-server
	newconfd "${FILESDIR}/argocd-repo-server.confd" argocd-repo-server
	newconfd "${FILESDIR}/argocd-application-controller.confd" argocd-application-controller
	newconfd "${FILESDIR}/argocd-applicationset-controller.confd" argocd-applicationset-controller
	newconfd "${FILESDIR}/argocd-notifications.confd" argocd-notifications
	if use systemd ; then
		systemd_dounit "${FILESDIR}/argocd-server.service"
		systemd_dounit "${FILESDIR}/argocd-repo-server.service"
		systemd_dounit "${FILESDIR}/argocd-application-controller.service"
		systemd_dounit "${FILESDIR}/argocd-applicationset-controller.service"
		systemd_dounit "${FILESDIR}/argocd-notifications.service"
	else
		newinitd "${FILESDIR}/argocd-server.initd" argocd-server
		newinitd "${FILESDIR}/argocd-repo-server.initd" argocd-repo-server
		newinitd "${FILESDIR}/argocd-application-controller.initd" argocd-application-controller
		newinitd "${FILESDIR}/argocd-applicationset-controller.initd" argocd-applicationset-controller
		newinitd "${FILESDIR}/argocd-notifications.initd" argocd-notifications
	fi

	diropts -m 0700 -o argocd -g argocd
	keepdir /var/lib/argocd /var/lib/argocd/tls /var/lib/argocd/ssh /var/lib/argocd/gpg
	diropts -m 0750 -o argocd -g argocd
	keepdir /var/log/argocd
}


# vim: filetype=ebuild
