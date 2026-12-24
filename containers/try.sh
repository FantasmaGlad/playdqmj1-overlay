#!/usr/bin/env bash
set -euo pipefail

readonly PACKAGE=games-rpg/playdqmj1-bin OLDER=0.0.1 REPOSITORY=/var/db/repos/playdqmj1
version=$(/overlay/scripts/version.sh)
architecture=$(portageq envvar ARCH)
ebuilds=$REPOSITORY/$PACKAGE
export FEATURES="-ipc-sandbox -network-sandbox -pid-sandbox -sandbox -usersandbox" NO_COLOR=1

fail() {
  echo "ERROR: $PACKAGE-$version on $architecture: $1" >&2
  exit 1
}

add_repository() {
  local source=/tmp/playdqmj1-overlay
  eselect profile set "default/linux/$architecture/23.0/desktop"
  getuto > /dev/null 2>&1 || fail "the keys of the Gentoo binary packages cannot be read"
  emerge --quiet --getbinpkg app-eselect/eselect-repository dev-vcs/git dev-util/pkgcheck
  git init --quiet "$source"
  cp -r /overlay/{games-rpg,metadata,profiles} "$source/"
  git -C "$source" add --all
  git -C "$source" -c user.name=test -c user.email=test@example.org commit --quiet --message test
  mkdir -p /etc/portage/repos.conf
  cp /usr/share/portage/config/repos.conf /etc/portage/repos.conf/gentoo.conf
  eselect repository add playdqmj1 git "file://$source"
  emaint sync --repo playdqmj1
  echo "$PACKAGE" >> /etc/portage/package.accept_keywords/playdqmj1
}

install_dependencies() {
  local plan
  plan=$(emerge --pretend --quiet --getbinpkg --onlydeps "$PACKAGE") || fail "its dependencies have no solution: $plan"
  ! grep -E '^\[ebuild .* (llvm-core/|media-libs/mesa|dev-lang/rust)' <<< "$plan" \
    || fail "these dependencies have no binary package, the images of try.Containerfile are too old"
  emerge --quiet --getbinpkg --onlydeps "$PACKAGE"
}

check_installed() {
  local shown named known library
  [ "$(portageq match / "$PACKAGE")" = "$PACKAGE-$1" ] || fail "Portage lists $(portageq match / "$PACKAGE")"
  shown=$(playdqmj1 --version) || fail "the command fails"
  [[ "$shown" = "playdqmj1 $version+"* ]] || fail "the command prints $shown"
  [ -s /usr/share/applications/wiki.dqmj1.PlayDQMJ1.desktop ] || fail "no entry in the menu"
  named=$(grep -aoE 'lib[A-Za-z0-9_+-]+\.so\.[0-9]+' /usr/bin/playdqmj1 | sed 's/.*lib/lib/' | sort -u)
  known=$(ldconfig -p)
  while read -r library; do
    grep -qF "$library " <<< "$known" || fail "the dependencies do not bring $library"
  done < <(grep -vxF libdbus-1.so.3 <<< "$named")
  echo "$1 installed: $shown, $(wc -l <<< "$named") libraries"
}

write_older() {
  sed "s/\${PV}/$version/" "$ebuilds/playdqmj1-bin-$version.ebuild" > "$ebuilds/playdqmj1-bin-$OLDER.ebuild"
  ebuild "$ebuilds/playdqmj1-bin-$OLDER.ebuild" manifest > /dev/null
}

check_altered() {
  local output
  sed -i "s/ SHA512 [0-9a-f]\{8\}/ SHA512 00000000/" "$ebuilds/Manifest"
  rm -f /var/cache/distfiles/playdqmj1-bin-*
  if output=$(emerge --fetchonly --nodeps "=$PACKAGE-$version" 2>&1); then
    fail "an archive that differs from the Manifest is accepted"
  fi
  grep -qF "VERIFY FAILED" <<< "$output" || fail "an archive that differs from the Manifest stops on: $output"
  echo "an archive that differs from the Manifest is refused"
}

add_repository
pkgcheck scan --repo "$REPOSITORY" --profiles stable --exit error,warning
install_dependencies
emerge --quiet "$PACKAGE"
check_installed "$version"
write_older
emerge --quiet "=$PACKAGE-$OLDER"
check_installed "$OLDER"
emerge --quiet --update "$PACKAGE"
check_installed "$version"
check_altered
emerge --quiet --depclean "$PACKAGE"
left=$(find /usr /opt /var/db/pkg -name '*dqmj1*')
[ -z "$left" ] || fail "the removal leaves $left"
echo "$PACKAGE-$version on $architecture: installed, updated and removed"
