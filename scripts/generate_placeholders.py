#!/usr/bin/env python3
"""
Generate placeholder food sprites for Dabba Dash.
Creates simple colored rectangles with shape outlines for each food item and rotation.
"""

from PIL import Image, ImageDraw
import os

# Food definitions from data/food_items.json
FOODS = {
    "roti": {
        "color": (232, 168, 124),  # #E8A87C
        "shapes": {
            0: [[1, 1]],  # horizontal 1x2
            1: [[1], [1]],  # vertical 2x1
        },
        "rotations": 2
    },
    "sabzi": {
        "color": (124, 179, 66),  # #7CB342
        "shapes": {
            0: [[1, 1], [1, 1]],  # 2x2 square
        },
        "rotations": 1
    },
    "chutney": {
        "color": (109, 76, 65),  # #6D4C41
        "shapes": {
            0: [[1]],  # 1x1
        },
        "rotations": 1
    },
    "rice": {
        "color": (245, 245, 245),  # #F5F5F5
        "shapes": {
            0: [[1, 1, 1]],  # horizontal 1x3
            1: [[1], [1], [1]],  # vertical 3x1
        },
        "rotations": 2
    },
    "dal": {
        "color": (255, 179, 0),  # #FFB300
        "shapes": {
            0: [[1, 0], [1, 1]],  # L shape
            1: [[1, 1], [0, 1]],  # rotated L
            2: [[1, 1], [1, 0]],  # rotated L
            3: [[1, 0], [1, 1]],  # rotated L
        },
        "rotations": 4
    },
    "papad": {
        "color": (232, 168, 124),  # #E8A87C
        "shapes": {
            0: [[1, 1, 1, 1]],  # horizontal 1x4
            1: [[1], [1], [1], [1]],  # vertical 4x1
        },
        "rotations": 2
    },
    "pickle": {
        "color": (216, 67, 21),  # #D84315
        "shapes": {
            0: [[0, 1, 0], [1, 1, 1]],  # T shape
            1: [[1, 0], [1, 1], [1, 0]],  # rotated T
            2: [[1, 1, 1], [0, 1, 0]],  # rotated T
            3: [[0, 1], [1, 1], [0, 1]],  # rotated T
        },
        "rotations": 4
    },
    "salad": {
        "color": (76, 175, 80),  # #4CAF50
        "shapes": {
            0: [[1, 1, 1], [1, 1, 1]],  # 2x3 rectangle
            1: [[1, 1], [1, 1], [1, 1]],  # 3x2 rectangle
        },
        "rotations": 2
    },
    "sweet": {
        "color": (236, 64, 122),  # #EC407A
        "shapes": {
            0: [[1, 1], [1, 1], [0, 1]],  # 2x2 + 1
            1: [[1, 1, 1], [1, 0, 0]],  # rotated
            2: [[1, 0], [1, 1], [1, 1]],  # rotated
            3: [[0, 0, 1], [1, 1, 1]],  # rotated
        },
        "rotations": 4
    },
    "egg": {
        "color": (255, 235, 59),  # #FFEB3B
        "shapes": {
            0: [[0, 1, 0], [1, 1, 1], [0, 1, 0]],  # cross (5 cells)
            1: [[0, 1, 0], [1, 1, 1], [0, 1, 0]],  # cross is rotationally symmetric
            2: [[0, 1, 0], [1, 1, 1], [0, 1, 0]],
            3: [[0, 1, 0], [1, 1, 1], [0, 1, 0]],
        },
        "rotations": 4
    },
}

CELL_SIZE = 64
CANVAS_SIZE = 64
OUTPUT_DIR = "assets/sprites/food"

def rotate_shape(shape, rotation):
    """Rotate shape 90 degrees clockwise rotation times."""
    result = shape
    for _ in range(rotation):
        # Transpose and reverse rows
        result = [list(row) for row in zip(*result[::-1])]
    return result

def draw_shape(draw, shape, color, cell_size, offset_x=0, offset_y=0):
    """Draw a shape as colored cells with borders."""
    rows = len(shape)
    cols = len(shape[0]) if rows > 0 else 0

    # Calculate centered position
    total_w = cols * cell_size
    total_h = rows * cell_size
    start_x = offset_x + (CANVAS_SIZE - total_w) // 2
    start_y = offset_y + (CANVAS_SIZE - total_h) // 2

    for y, row in enumerate(shape):
        for x, cell in enumerate(row):
            if cell == 1:
                x1 = start_x + x * cell_size
                y1 = start_y + y * cell_size
                x2 = x1 + cell_size
                y2 = y1 + cell_size

                # Draw filled cell
                draw.rectangle([x1, y1, x2-1, y2-1], fill=color)

                # Draw border (darker)
                border_color = tuple(max(0, c - 50) for c in color)
                draw.rectangle([x1, y1, x2-1, y2-1], outline=border_color, width=2)

def generate_food_sprites():
    """Generate all food sprites."""
    os.makedirs(OUTPUT_DIR, exist_ok=True)

    for food_id, data in FOODS.items():
        base_shape = data["shapes"][0]
        color = data["color"]
        max_rot = data["rotations"]

        for rot in range(max_rot):
            # Create transparent canvas
            img = Image.new("RGBA", (CANVAS_SIZE, CANVAS_SIZE), (0, 0, 0, 0))
            draw = ImageDraw.Draw(img)

            # Get rotated shape
            if rot == 0:
                shape = base_shape
            else:
                shape = rotate_shape(base_shape, rot)

            # Draw shape
            draw_shape(draw, shape, color, CELL_SIZE)

            # Save
            filename = f"{food_id}_{rot}.png"
            filepath = os.path.join(OUTPUT_DIR, filename)
            img.save(filepath)
            print(f"Generated: {filepath}")

def generate_tiffin_sprites():
    """Generate tiffin grid cell sprites."""
    output_dir = "assets/sprites/tiffin"
    os.makedirs(output_dir, exist_ok=True)

    # Cell types
    cells = {
        "cell_empty": (30, 30, 35),       # Dark background
        "cell_compartment": (50, 45, 38),  # Metal texture color
        "cell_blocked": (20, 20, 25),      # Darker
        "cell_hover": (0, 150, 0),         # Green highlight
        "cell_invalid": (200, 0, 0),       # Red highlight
    }

    for name, color in cells.items():
        img = Image.new("RGBA", (CANVAS_SIZE, CANVAS_SIZE), (0, 0, 0, 0))
        draw = ImageDraw.Draw(img)

        # Draw cell background
        draw.rectangle([0, 0, CANVAS_SIZE-1, CANVAS_SIZE-1], fill=color + (255,))

        # Add subtle border
        border_color = tuple(max(0, c - 20) for c in color)
        draw.rectangle([0, 0, CANVAS_SIZE-1, CANVAS_SIZE-1], outline=border_color + (255,), width=1)

        # Special patterns
        if name == "cell_blocked":
            # X pattern
            draw.line([(4, 4), (CANVAS_SIZE-4, CANVAS_SIZE-4)], fill=(100, 100, 100, 255), width=2)
            draw.line([(CANVAS_SIZE-4, 4), (4, CANVAS_SIZE-4)], fill=(100, 100, 100, 255), width=2)
        elif name == "cell_compartment":
            # Subtle metal lines
            for i in range(0, CANVAS_SIZE, 8):
                draw.line([(i, 0), (i, CANVAS_SIZE)], fill=(70, 65, 58, 100), width=1)

        filepath = os.path.join(output_dir, f"{name}.png")
        img.save(filepath)
        print(f"Generated: {filepath}")

    # Dividers
    # Vertical divider
    img = Image.new("RGBA", (4, CANVAS_SIZE), (80, 70, 60, 255))
    img.save(os.path.join(output_dir, "divider_v.png"))

    # Horizontal divider
    img = Image.new("RGBA", (CANVAS_SIZE, 4), (80, 70, 60, 255))
    img.save(os.path.join(output_dir, "divider_h.png"))

    # 9-slice frame (metal rim)
    frame = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    draw = ImageDraw.Draw(frame)
    # Draw a frame border
    draw.rectangle([0, 0, 63, 63], outline=(120, 110, 100, 255), width=4)
    draw.rectangle([2, 2, 61, 61], outline=(80, 70, 60, 255), width=2)
    frame.save(os.path.join(output_dir, "frame_metal.9.png"))
    print(f"Generated: {output_dir}/frame_metal.9.png")

def generate_ui_sprites():
    """Generate basic UI sprites."""
    output_dir = "assets/sprites/ui"
    os.makedirs(output_dir, exist_ok=True)

    # Button backgrounds (9-slice)
    buttons = {
        "btn_primary": (255, 140, 0),      # Orange
        "btn_secondary": (70, 70, 80),     # Dark gray
        "btn_icon": (50, 50, 60),          # Darker
        "btn_palette": (60, 55, 50),       # Brown-ish
    }

    for name, color in buttons.items():
        sizes = {
            "btn_primary": (320, 72),
            "btn_secondary": (320, 72),
            "btn_icon": (56, 56),
            "btn_palette": (100, 100),
        }
        w, h = sizes[name]
        img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        draw = ImageDraw.Draw(img)

        # Rounded rect background
        radius = 12
        draw.rounded_rectangle([0, 0, w-1, h-1], radius=radius, fill=color + (255,))
        # Highlight top
        highlight = tuple(min(255, c + 40) for c in color)
        draw.rounded_rectangle([2, 2, w-3, h//2], radius=radius, fill=highlight + (255,))
        # Border
        border = tuple(max(0, c - 30) for c in color)
        draw.rounded_rectangle([0, 0, w-1, h-1], radius=radius, outline=border + (255,), width=2)

        filepath = os.path.join(output_dir, f"{name}.9.png")
        img.save(filepath)
        print(f"Generated: {filepath}")

    # Panels
    panels = {
        "panel_bg": (20, 20, 25, 200),       # Semi-transparent dark
        "panel_card": (245, 240, 230, 255),  # Cream card
        "panel_modal": (30, 30, 35, 240),    # Modal dark
    }

    for name, color in panels.items():
        img = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
        draw = ImageDraw.Draw(img)
        draw.rounded_rectangle([0, 0, 63, 63], radius=8, fill=color)
        filepath = os.path.join(output_dir, f"{name}.9.png")
        img.save(filepath)
        print(f"Generated: {filepath}")

    # Progress bars
    img = Image.new("RGBA", (200, 16), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle([0, 0, 199, 15], radius=8, fill=(40, 40, 50, 255))
    img.save(os.path.join(output_dir, "progress_bar_bg.9.png"))

    img = Image.new("RGBA", (200, 16), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle([0, 0, 199, 15], radius=8, fill=(255, 140, 0, 255))
    img.save(os.path.join(output_dir, "progress_bar_fill.9.png"))
    print(f"Generated progress bars")

    # Stars
    for name, fill in [("star_empty", None), ("star_filled", (255, 200, 0))]:
        img = Image.new("RGBA", (28, 28), (0, 0, 0, 0))
        draw = ImageDraw.Draw(img)
        # Draw 5-pointed star
        cx, cy = 14, 14
        outer_r = 12
        inner_r = 5
        points = []
        for i in range(10):
            angle = i * 36 - 90  # Start at top
            r = outer_r if i % 2 == 0 else inner_r
            x = cx + r * (angle / 180 * 3.14159).cos() if hasattr(float, 'cos') else cx + r * __import__('math').cos(angle * 3.14159 / 180)
            y = cy + r * __import__('math').sin(angle * 3.14159 / 180)
            points.append((x, y))
        if fill:
            draw.polygon(points, fill=fill + (255,))
        draw.polygon(points, outline=(200, 180, 0, 255), width=2)
        img.save(os.path.join(output_dir, f"{name}.png"))
        print(f"Generated: {name}.png")

    # Icons
    icons = {
        "icon_hint": "💡",
        "icon_undo": "↩",
        "icon_coin": "💰",
    }

    for name, emoji in icons.items():
        img = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
        draw = ImageDraw.Draw(img)
        # Simple emoji placeholder - just draw a circle
        if "hint" in name:
            draw.ellipse([2, 2, 21, 21], fill=(255, 200, 0, 255))
            draw.ellipse([6, 6, 17, 17], fill=(0, 0, 0, 0))
        elif "undo" in name:
            draw.arc([2, 2, 21, 21], 0, 270, fill=(200, 200, 200, 255), width=3)
        elif "coin" in name:
            draw.ellipse([2, 2, 21, 21], fill=(255, 215, 0, 255))
            draw.ellipse([6, 6, 17, 17], fill=(255, 235, 100, 255))
        img.save(os.path.join(output_dir, f"{name}.png"))
        print(f"Generated: {name}.png")

    # Logo placeholder
    img = Image.new("RGBA", (200, 200), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle([10, 10, 190, 190], radius=20, fill=(255, 140, 0, 255))
    draw.ellipse([50, 50, 150, 150], fill=(255, 200, 0, 255))
    img.save(os.path.join(output_dir, "logo.png"))
    print("Generated: logo.png")

    # Tiffin icon
    img = Image.new("RGBA", (120, 120), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle([10, 20, 110, 100], radius=8, fill=(100, 90, 80, 255))
    draw.rounded_rectangle([20, 30, 100, 90], radius=4, fill=(60, 55, 50, 255))
    img.save(os.path.join(output_dir, "icon_tiffin.png"))
    print("Generated: icon_tiffin.png")

    # Background pattern
    img = Image.new("RGBA", (512, 512), (30, 28, 25, 255))
    draw = ImageDraw.Draw(img)
    for x in range(0, 512, 32):
        for y in range(0, 512, 32):
            if (x + y) % 64 == 0:
                draw.rectangle([x, y, x+31, y+31], fill=(40, 38, 35, 255))
    img.save(os.path.join(output_dir, "bg_pattern.png"))
    print("Generated: bg_pattern.png")

def generate_backgrounds():
    """Generate chapter background placeholders."""
    output_dir = "assets/sprites/backgrounds"
    os.makedirs(output_dir, exist_ok=True)

    backgrounds = {
        "bg_home_kitchen": {
            "base": (255, 220, 180),  # Warm kitchen
            "accent": (200, 120, 60),
        },
        "bg_school_tiffin": {
            "base": (180, 220, 255),  # Cool school
            "accent": (80, 140, 200),
        },
    }

    for name, colors in backgrounds.items():
        img = Image.new("RGB", (1080, 1920), colors["base"])
        draw = ImageDraw.Draw(img)

        # Add some decorative elements
        for i in range(20):
            x = (i * 137) % 1080
            y = (i * 211) % 1920
            size = 50 + (i * 17) % 100
            alpha = 30 + (i * 11) % 50
            color = colors["accent"] + (alpha,)
            draw.ellipse([x, y, x+size, y+size], fill=color)

        # Gradient overlay
        for y in range(1920):
            alpha = int(40 * (y / 1920))
            draw.line([(0, y), (1080, y)], fill=(0, 0, 0, alpha))

        filepath = os.path.join(output_dir, f"{name}.webp")
        img.save(filepath, "WEBP", quality=80)
        print(f"Generated: {filepath}")

if __name__ == "__main__":
    print("Generating placeholder assets...")
    print("\n=== Food Sprites ===")
    generate_food_sprites()

    print("\n=== Tiffin Sprites ===")
    generate_tiffin_sprites()

    print("\n=== UI Sprites ===")
    generate_ui_sprites()

    print("\n=== Backgrounds ===")
    generate_backgrounds()

    print("\n✅ All placeholder assets generated!")