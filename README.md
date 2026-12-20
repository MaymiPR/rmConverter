# rmConverter

rmConverter converts documents on a reMarkable tablet itself: a PDF becomes a notebook with typed text, and a
notebook becomes a PDF whose handwriting stays erasable strokes. It runs on the tablet with no server and no Wi-Fi,
for reMarkable software 3.29 with xovi, and keeps the replaced form so converting back loses nothing.

It is a small static Rust program, `rm-convert`, with xovi's start hook and a menu patch. The self-hosted cloud
[rmfakecloud-rs](https://github.com/MaymiPR/rmfakecloud-rs) installs it on a linked tablet and uses its library for
the converts it does itself.

## What it does

Hold a document in the file list, tap **More**, then **Convert to notebook** (on a PDF) or **Convert to PDF** (on a
notebook). With several documents selected the entry shows when all are of one kind, and converts them one after the
other in one go.

- **Convert to notebook** makes a notebook with one page for each PDF page, holding that page's text as typed text.
  A page without text, as a scan has, is blank. The handwriting of each PDF page is on its notebook page, in a layer
  named after the PDF page.
- **Convert to PDF** draws the notebook's pages as a PDF. The handwriting stays handwriting: it lies on the PDF's
  pages as strokes, which the reMarkable can still erase and move.
- **Back again:** the form that is replaced is kept whole on the reMarkable. Converting back brings that same
  document back, with what was written on the other form since.

The new document appears in the same folder under the same name, and the replaced one goes to the reMarkable's
trash. The reMarkable's normal sync carries both changes to the cloud afterwards.

With [rmObsidian](https://github.com/MaymiPR/rmObsidian)'s menu patch set up, the **Convert** entry first asks the
server which documents it converts itself (notes sent from a vault, and documents it keeps the other form of), sends
those to the server and converts the others here.

## What it needs

- reMarkable software 3.29.1 with [xovi](https://github.com/asivery/xovi) and its qt-resource-rebuilder extension.
  Built for the Paper Pro family (`aarch64`) and reMarkable 1 and 2 (`armv7`); tested on a Paper Pro Move.
- **USB web interface** switched on (Settings, Storage). The program hands the new document to reMarkable UI through
  it, on the tablet itself; no cable is needed.
- The document on the reMarkable: one that is archived to the cloud is brought back first.

Ebooks and folders are not converted. A PDF locked with a password is refused, and nothing is changed.

## Install

rmfakecloud-rs installs it from the tablet's page (Tools, Server packages, rmConverter): it downloads this
repository's release, checks each file against the sha256 it pins, and restarts reMarkable UI.

By hand, from a [release](https://github.com/MaymiPR/rmConverter/releases/latest), after checking the files against
`SHA256SUMS`:

| Release file | Where on the reMarkable | What it is |
|---|---|---|
| `rm-convert-<version>-aarch64` or `-armv7` | `/home/root/rm-convert/rm-convert` (mode 755) | the program |
| `rm-convert.sh` | `/home/root/xovi/scripts/post-start/rm-convert.sh` (mode 755) | xovi's start hook |
| `rm-convert-3.29.qmd` | `/home/root/xovi/exthome/qt-resource-rebuilder/rm-convert-3.29.qmd` | the menu entry |

Then start xovi again. The release files carry a build provenance attestation: `gh attestation verify <file> -R
MaymiPR/rmConverter` shows that this repository's release workflow built them.

To remove it, delete the three files, run `systemctl stop rm-convert` and start xovi again. The documents it kept stay
in `/home/root/rm-convert/kept`; delete that folder only when none of them is wanted back.

## How it runs

The program listens on `127.0.0.1:7391` only. The hook starts it as a transient systemd unit, `rm-convert`, so
nothing is written to the system partition; after a boot it runs again once xovi is started. Its folder,
`/home/root/rm-convert`, holds `state.json` (which document is which form) and `kept/` (the replaced forms). An owner
who has their own copies of the reMarkable's fonts can put them in `/home/root/rm-convert/fonts`; typed text in a PDF
is then set in them.

```text
rm-convert serve [127.0.0.1:7391]                  wait for the menu
rm-convert convert <id> [pdf|notebook|toggle]      convert one document from a shell
rm-convert version
```

## When something does not work

| What shows | Why | What to do |
|---|---|---|
| **rmConverter is not running** | the program does not answer and no server convert is set up | restart reMarkable UI from Tools on the server's tablet page, or start xovi again, which runs the start hook |
| **Not converted: ... switch it on in Settings, Storage** | the USB web interface is off | switch it on and convert again |
| **Not converted: the document is in the cloud only** | the document is archived to the cloud | bring it back to the reMarkable first |
| **Converted; the replaced documents stay in My files** | the selection changed while the convert ran | move the replaced documents to the trash by hand |

`journalctl -u rm-convert` on the reMarkable shows one line for each document, and how long a convert took.

## The code

| Folder | What it is |
|---|---|
| `crates/convert` | `rmconvert`, the library: a PDF and a notebook, each made from the other, and typed text written as `.rm` version 6. rmfakecloud-rs uses it, pinned by commit. |
| `tablet/convert` | `rm-convert`, the program, with its start hook and menu patch |
| `fuzz` | fuzz targets for every input read from outside: pages, PDFs, `.rmdoc` archives and Markdown |

The reMarkable formats come from [rmapi-rs](https://github.com/MaymiPR/rmapi-rs), pinned by commit.

## Contributing, security and licence

See [CONTRIBUTING.md](CONTRIBUTING.md). Report a weakness privately as [SECURITY.md](SECURITY.md) says. rmConverter
is licensed under the GNU Affero General Public License v3.0 ([LICENSE](LICENSE)). It began in rmfakecloud-rs, whose
history for these folders it keeps. Sample pages in `tests/fixtures/rm6` come from
[rmc](https://github.com/ricklupton/rmc) (MIT) as their README says.
