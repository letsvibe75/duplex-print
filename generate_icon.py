#!/usr/bin/env python3
"""
Generate DuplexPrint App Icon
Design: Blue background with white printer, hand, and flip arrows
"""

from PIL import Image, ImageDraw
import math

# Icon size and colors
SIZE = 1024
MARGIN = 80
BLUE_MAIN = (0, 120, 255)  # #007AFF
BLUE_DARK = (0, 102, 235)  # Darker blue
WHITE = (255, 255, 255)
RADIUS = 200  # Corner radius

# Create image with gradient background
image = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
draw = ImageDraw.Draw(image)

# Draw rounded rectangle background (gradient simulation)
for y in range(SIZE):
    # Calculate gradient color
    ratio = y / SIZE
    r = int(BLUE_MAIN[0] * (1 - ratio) + BLUE_DARK[0] * ratio)
    g = int(BLUE_MAIN[1] * (1 - ratio) + BLUE_DARK[1] * ratio)
    b = int(BLUE_MAIN[2] * (1 - ratio) + BLUE_DARK[2] * ratio)
    draw.line([(0, y), (SIZE, y)], fill=(r, g, b))

# Draw rounded corners (manually clip to rounded rectangle)
corner_size = RADIUS * 2
for corner_y in range(RADIUS):
    for corner_x in range(RADIUS):
        # Top-left
        dist = math.sqrt(corner_x ** 2 + corner_y ** 2)
        if dist > RADIUS:
            image.putpixel((corner_x, corner_y), (0, 0, 0, 0))
        # Top-right
        dist = math.sqrt((SIZE - corner_x) ** 2 + corner_y ** 2)
        if dist > RADIUS:
            image.putpixel((SIZE - corner_x - 1, corner_y), (0, 0, 0, 0))
        # Bottom-left
        dist = math.sqrt(corner_x ** 2 + (SIZE - corner_y) ** 2)
        if dist > RADIUS:
            image.putpixel((corner_x, SIZE - corner_y - 1), (0, 0, 0, 0))
        # Bottom-right
        dist = math.sqrt((SIZE - corner_x) ** 2 + (SIZE - corner_y) ** 2)
        if dist > RADIUS:
            image.putpixel((SIZE - corner_x - 1, SIZE - corner_y - 1), (0, 0, 0, 0))

draw = ImageDraw.Draw(image)

# Draw printer (top section)
printer_y = MARGIN + 50
printer_width = 150
printer_height = 110

# Printer body
draw.rounded_rectangle(
    [(SIZE // 2 - printer_width // 2, printer_y),
     (SIZE // 2 + printer_width // 2, printer_y + printer_height)],
    radius=15,
    outline=WHITE,
    width=8
)

# Paper lines in printer
line_spacing = 20
for i in range(3):
    y = printer_y + 30 + i * line_spacing
    draw.line(
        [(SIZE // 2 - printer_width // 2 + 20, y),
         (SIZE // 2 + printer_width // 2 - 20, y)],
        fill=WHITE,
        width=6
    )

# Paper coming out
paper_out_y = printer_y + printer_height + 20
draw.rounded_rectangle(
    [(SIZE // 2 - 80, paper_out_y),
     (SIZE // 2 + 80, paper_out_y + 30)],
    radius=8,
    outline=WHITE,
    width=7
)

# Hand flipping section (bottom)
hand_y = SIZE // 2 + 100
paper_width = 120
paper_height = 100

# Back paper sheet
draw.rounded_rectangle(
    [(SIZE // 2 - paper_width // 2, hand_y + 15),
     (SIZE // 2 + paper_width // 2, hand_y + 15 + paper_height)],
    radius=12,
    outline=WHITE,
    width=7
)

# Front paper sheet (being flipped)
draw.rounded_rectangle(
    [(SIZE // 2 - paper_width // 2, hand_y - 15),
     (SIZE // 2 + paper_width // 2, hand_y - 15 + paper_height)],
    radius=12,
    fill=WHITE,
    outline=WHITE,
    width=7
)

# Hand (thumb and fingers)
hand_cx = SIZE // 2 + 140
hand_cy = hand_y - 50

# Thumb
thumb_angle = 35 * math.pi / 180
thumb_len = 50
draw.ellipse(
    [(hand_cx - 18, hand_cy - 80),
     (hand_cx + 18, hand_cy - 20)],
    fill=WHITE,
    outline=WHITE
)

# Fingers
finger_x_offset = 100
for i, fx in enumerate([0, 40]):
    draw.ellipse(
        [(hand_cx + finger_x_offset + fx - 15, hand_cy - 90),
         (hand_cx + finger_x_offset + fx + 15, hand_cy - 10)],
        fill=WHITE,
        outline=WHITE
    )

# Flip arrow (curved)
arrow_start_x = SIZE // 2 + 200
arrow_start_y = hand_y - 80
arrow_end_x = SIZE // 2 + 300
arrow_end_y = hand_y - 180

# Draw curved arrow
points = []
for t in range(0, 101):
    ratio = t / 100
    # Quadratic bezier curve
    x = (1 - ratio) ** 2 * arrow_start_x + 2 * (1 - ratio) * ratio * (arrow_start_x + 150) + ratio ** 2 * arrow_end_x
    y = (1 - ratio) ** 2 * arrow_start_y + 2 * (1 - ratio) * ratio * (arrow_start_y - 150) + ratio ** 2 * arrow_end_y
    points.append((x, y))

if len(points) > 1:
    for i in range(len(points) - 1):
        draw.line([points[i], points[i + 1]], fill=WHITE, width=10)

# Arrow head
arrow_size = 25
draw.polygon(
    [(arrow_end_x, arrow_end_y),
     (arrow_end_x - 30, arrow_end_y + 20),
     (arrow_end_x - 20, arrow_end_y - 20)],
    fill=WHITE
)

# Save image
output_path = '/tmp/DuplexPrint_AppIcon_1024.png'
image.save(output_path, 'PNG')
print(f"✅ App icon generated: {output_path}")
print(f"Size: {SIZE}x{SIZE} pixels")
