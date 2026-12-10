from pathlib import Path
import math
import struct
import zlib

ROOT = Path(__file__).resolve().parent.parent
OUTPUT = ROOT / "assets" / "branding"
OUTPUT.mkdir(parents=True, exist_ok=True)

class Canvas:
    def __init__(self, size, background):
        self.size = size
        self.rows = [
            bytearray(bytes(background) * size)
            for _ in range(size)
        ]

    def span(self, y, x1, x2, color):
        start = max(0, math.ceil(x1))
        end = min(self.size, math.floor(x2))

        if 0 <= y < self.size and end > start:
            self.rows[y][4 * start:4 * end] = (
                bytes(color) * (end - start)
            )

    def circle(self, cx, cy, radius, color):
        first = max(0, math.floor(cy - radius))
        last = min(
            self.size,
            math.ceil(cy + radius),
        )

        for y in range(first, last):
            distance = radius ** 2 - (y + 0.5 - cy) ** 2

            if distance > 0:
                half = math.sqrt(distance)
                self.span(
                    y,
                    cx - half,
                    cx + half,
                    color,
                )

    def polygon(self, points, color):
        first = max(0, math.floor(
            min(y for _, y in points)
        ))
        last = min(self.size, math.ceil(
            max(y for _, y in points)
        ))

        for y in range(first, last):
            current_y = y + 0.5
            intersections = []

            for index, (x1, y1) in enumerate(points):
                x2, y2 = points[
                    (index + 1) % len(points)
                ]

                if (
                    y1 <= current_y < y2
                    or y2 <= current_y < y1
                ):
                    x = x1 + (
                        (current_y - y1)
                        * (x2 - x1)
                        / (y2 - y1)
                    )
                    intersections.append(x)

            intersections.sort()

            for index in range(
                0,
                len(intersections) - 1,
                2,
            ):
                self.span(
                    y,
                    intersections[index],
                    intersections[index + 1],
                    color,
                )

    def save(self, path):
        def chunk(name, data):
            return (
                struct.pack("!I", len(data))
                + name
                + data
                + struct.pack(
                    "!I",
                    zlib.crc32(name + data) & 0xFFFFFFFF,
                )
            )

        raw = b"".join(
            b"\x00" + bytes(row)
            for row in self.rows
        )

        header = struct.pack(
            "!2I5B",
            self.size,
            self.size,
            8,
            6,
            0,
            0,
            0,
        )

        png = (
            b"\x89PNG\r\n\x1a\n"
            + chunk(b"IHDR", header)
            + chunk(b"IDAT", zlib.compress(raw, 9))
            + chunk(b"IEND", b"")
        )

        path.write_bytes(png)

def draw_logo(canvas, scale):
    def point(x, y):
        return (
            (x - 512) * scale + canvas.size / 2,
            (y - 512) * scale + canvas.size / 2,
        )

    def polygon(points, color):
        canvas.polygon(
            [point(x, y) for x, y in points],
            color,
        )

    cream = (237, 250, 241, 255)
    mint = (198, 233, 219, 255)
    deep = (20, 89, 72, 255)
    teal = (52, 151, 119, 255)
    gold = (235, 183, 94, 255)

    cx, cy = point(512, 512)

    canvas.circle(
        cx, cy, 369 * scale, cream
    )
    canvas.circle(
        cx, cy, 352 * scale, mint
    )

    sx, sy = point(629, 396)
    canvas.circle(
        sx, sy, 42 * scale, gold
    )

    polygon(
        [(266, 714), (440, 413), (618, 714)],
        deep,
    )

    polygon(
        [(470, 714), (612, 486), (760, 714)],
        teal,
    )

    polygon(
        [
            (400, 482), (440, 413),
            (481, 485), (451, 464),
            (436, 473), (418, 464),
        ],
        cream,
    )

    polygon(
        [
            (583, 531), (612, 486),
            (644, 535), (617, 522),
            (603, 529),
        ],
        cream,
    )

    polygon(
        [
            (275, 714), (749, 714),
            (733, 739), (291, 739),
        ],
        deep,
    )

    polygon(
        [
            (277, 374), (289, 346),
            (302, 374), (289, 402),
        ],
        gold,
    )

    polygon(
        [
            (266, 374), (289, 365),
            (312, 374), (289, 383),
        ],
        gold,
    )

images = [
    (
        "icon.png",
        1024,
        1.0,
        (23, 59, 50, 255),
    ),
    (
        "foreground.png",
        1024,
        0.84,
        (0, 0, 0, 0),
    ),
    (
        "splash.png",
        1152,
        0.84,
        (0, 0, 0, 0),
    ),
]

for filename, size, scale, background in images:
    canvas = Canvas(size, background)
    draw_logo(canvas, scale)
    canvas.save(OUTPUT / filename)
    print("Created:", filename)

print("Hidden Earth branding ready.")
