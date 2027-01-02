import gzip
import io
import struct
import subprocess
import sys
import tarfile
import tempfile
import unittest
from pathlib import Path

import recup_inventaire as r

UID = "11111111-2222-3333-4444-555555555555"


def nom(s):
    b = s.encode()
    return struct.pack(">H", len(b)) + b


def tag(genre, cle, corps):
    return bytes([genre]) + nom(cle) + corps


def compound(*tags):
    return b"".join(tags) + b"\x00"


def liste(genre, *corps):
    return struct.pack(">Bi", genre, len(corps)) + b"".join(corps)


def dat(*tags):
    return gzip.compress(tag(10, "", compound(*tags)))


JOUEUR = dat(
    tag(9, "Inventory", liste(10, compound(tag(3, "count", struct.pack(">i", 64))), compound())),
    tag(9, "EnderItems", liste(10, compound())),
    tag(10, "equipment", compound(tag(10, "head", compound()))),
    tag(9, "Pos", liste(6, *(struct.pack(">d", v) for v in (1.4, 64, -3.6)))),
    tag(8, "Dimension", nom("minecraft:overworld")),
    tag(11, "ints", struct.pack(">iii", 2, 1, 2)),
    tag(12, "longs", struct.pack(">iq", 1, 5)),
    tag(7, "octets", struct.pack(">i", 3) + b"abc"),
)
AVANT = tag(8, "LevelName", nom("survie"))
APRES = tag(4, "Time", struct.pack(">q", 99))
LEVEL = dat(tag(10, "Data", compound(AVANT, tag(10, "Player", compound(APRES)), APRES)))
SANS_JOUEUR = dat(tag(10, "Data", compound(AVANT, APRES)))


class Essais(unittest.TestCase):
    def test_restauration_complete(self):
        with tempfile.TemporaryDirectory() as d:
            d = Path(d)
            monde = d / "survie"
            monde.mkdir()
            (monde / "level.dat").write_bytes(LEVEL)
            archive = d / "sauvegarde.tar.gz"
            with tarfile.open(archive, "w:gz") as tar:
                for chemin in (f"x/survie/playerdata/{r.uuid_hors_ligne('Steve')}.dat",
                               f"x/survie/../../{UID}.dat"):
                    m = tarfile.TarInfo(chemin)
                    m.size = len(JOUEUR)
                    tar.addfile(m, io.BytesIO(JOUEUR))
            p = subprocess.run(
                [sys.executable, str(Path(r.__file__).resolve()), "--archive", str(archive),
                 "--monde-nom", "survie", "--pseudo", "Steve", "--uuid", UID, "--monde", str(monde)],
                input=b"\n", capture_output=True, cwd=d)
            self.assertEqual(p.returncode, 0, p.stderr)
            self.assertEqual((monde / "playerdata" / f"{UID}.dat").read_bytes(), JOUEUR)
            self.assertFalse((d.parent / f"{UID}.dat").exists())
            self.assertEqual(gzip.decompress((monde / "level.dat").read_bytes()),
                             gzip.decompress(SANS_JOUEUR))
            self.assertEqual(next(d.glob("sauvegarde_survie_*/level.dat")).read_bytes(), LEVEL)
            self.assertIn(b": 2 emplacements", p.stdout)
            self.assertIn(b"1 -4 ", p.stdout.replace(b"64 ", b""))

    def test_level_sans_joueur_intact(self):
        with tempfile.TemporaryDirectory() as d:
            level = Path(d) / "level.dat"
            level.write_bytes(SANS_JOUEUR)
            self.assertFalse(r.retirer_joueur(level))
            self.assertEqual(level.read_bytes(), SANS_JOUEUR)


if __name__ == "__main__":
    unittest.main()
