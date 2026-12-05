# Releasing howly (GitHub + AUR)

GitHub holds the source; the AUR holds only the build recipe (`PKGBUILD`,
`.SRCINFO`, `howly.install`). `yay -S howly` downloads the recipe from the AUR,
and the recipe downloads the tagged source tarball from GitHub. Each release
therefore needs a **tag on GitHub** first, then an **update on the AUR**.

One AUR repository, `howly` (the `pkgbase`), builds all three packages:
`howly`, `howly-kde` and `howly-gnome`.

## One-time setup

1. Create an account at <https://aur.archlinux.org/register>.
2. Add an SSH public key under *My Account → SSH Public Key*. A separate key is
   tidy:
   ```bash
   ssh-keygen -t ed25519 -f ~/.ssh/aur -C aur
   cat ~/.ssh/aur.pub          # paste this into the AUR account page
   ```
   and in `~/.ssh/config`:
   ```
   Host aur.archlinux.org
     IdentityFile ~/.ssh/aur
     User aur
   ```
3. Tools: `sudo pacman -S --needed pacman-contrib namcap`
   (`updpkgsums` is in `pacman-contrib`; `namcap` checks packages).

## Every release

1. **Release on GitHub.** The release commit is on `main` and pushed:
   ```bash
   git switch main && git merge --ff-only <branch> && git push
   git tag -s v0.1.0 -m "howly 0.1.0"      # signed tag
   git push origin v0.1.0
   ```
   Optionally create a GitHub Release from the tag (notes, screenshots).

2. **Update the recipe** in `packaging/aur/`:
   ```bash
   cd packaging/aur
   # pkgver=0.1.0 and pkgrel=1 in PKGBUILD (pkgrel back to 1 for a new pkgver)
   updpkgsums                               # replaces SKIP with the tarball's sha256
   makepkg -f                               # builds from the GitHub tarball
   namcap PKGBUILD *.pkg.tar.zst            # optional lint
   makepkg --printsrcinfo > .SRCINFO
   ```
   Commit the `PKGBUILD` (and `.SRCINFO`) change in this repo.

3. **Push to the AUR.**
   ```bash
   git clone ssh://aur@aur.archlinux.org/howly.git ~/aur/howly   # first time: an empty repo, that's fine
   cp PKGBUILD .SRCINFO howly.install ~/aur/howly/
   cd ~/aur/howly
   git add PKGBUILD .SRCINFO howly.install
   git commit -m "howly 0.1.0"
   git push origin HEAD:master              # the AUR only accepts the master branch
   ```
   The package page is then <https://aur.archlinux.org/pkgbase/howly>, and
   `yay -S howly howly-kde` works for everyone.

## Notes

- The AUR repo must contain `.SRCINFO` matching the `PKGBUILD`; the AUR rejects
  pushes without it.
- Don't put build artefacts (`*.tar.gz`, `*.pkg.tar.zst`, `src/`, `pkg/`) into the
  AUR repo.
- `owly` is itself an AUR package; yay resolves it as a dependency.
- A fix to only the recipe (not the source) bumps `pkgrel`, not `pkgver`.
