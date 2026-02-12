#!/usr/bin/env python3
"""
Generate Quran Playback Artwork for FurQan App
Creates a beautiful 1024x1024 PNG for media notifications during Quran recitation
Matches the emerald/teal/cyan color palette with calm, spiritual design
"""

from PIL import Image, ImageDraw, ImageFont, ImageFilter
import math
import os

# FurQan App Color Palette
EMERALD_500 = (16, 185, 129)     # #10B981
EMERALD_600 = (5, 150, 105)      # #059669
EMERALD_700 = (4, 120, 87)       # #047857
EMERALD_800 = (6, 95, 70)        # #065F46
TEAL_500 = (20, 184, 166)        # #14B8A6
TEAL_600 = (13, 148, 136)        # #0D9488
TEAL_700 = (15, 118, 110)        # #0F766E
CYAN_500 = (6, 182, 212)         # #06B6D4
CYAN_600 = (8, 145, 178)         # #0891B2

# Design Constants
SIZE = 1024
CENTER = SIZE // 2
WHITE = (255, 255, 255)
WHITE_05 = (255, 255, 255, 13)   # white with 5% opacity
WHITE_10 = (255, 255, 255, 26)   # white with 10% opacity
WHITE_15 = (255, 255, 255, 38)   # white with 15% opacity
WHITE_20 = (255, 255, 255, 51)   # white with 20% opacity
WHITE_25 = (255, 255, 255, 64)   # white with 25% opacity
WHITE_85 = (255, 255, 255, 217)  # white with 85% opacity
GOLD = (212, 175, 55)            # #D4AF37 - Islamic gold
GOLD_10 = (212, 175, 55, 26)     # gold with 10% opacity


def create_gradient_background():
    """Create a beautiful multi-layer gradient with depth"""
    image = Image.new('RGB', (SIZE, SIZE))
    draw = ImageDraw.Draw(image)
    
    # Create elegant radial gradient with multiple color stops
    center_x = CENTER
    center_y = CENTER
    max_radius = SIZE * 0.8
    
    for y in range(SIZE):
        for x in range(SIZE):
            # Calculate distance from center
            dx = x - center_x
            dy = y - center_y
            distance = math.sqrt(dx * dx + dy * dy)
            
            # Calculate position (0.0 to 1.0)
            t = min(distance / max_radius, 1.0)
            
            # Smooth gradient with three color stops for depth
            if t < 0.3:
                # Center: lighter emerald
                local_t = t / 0.3
                r = int(TEAL_600[0] + (EMERALD_600[0] - TEAL_600[0]) * local_t)
                g = int(TEAL_600[1] + (EMERALD_600[1] - TEAL_600[1]) * local_t)
                b = int(TEAL_600[2] + (EMERALD_600[2] - TEAL_600[2]) * local_t)
            elif t < 0.7:
                # Middle: emerald to deeper teal
                local_t = (t - 0.3) / 0.4
                r = int(EMERALD_600[0] + (EMERALD_700[0] - EMERALD_600[0]) * local_t)
                g = int(EMERALD_600[1] + (EMERALD_700[1] - EMERALD_600[1]) * local_t)
                b = int(EMERALD_600[2] + (EMERALD_700[2] - EMERALD_600[2]) * local_t)
            else:
                # Edges: deep emerald
                local_t = (t - 0.7) / 0.3
                r = int(EMERALD_700[0] + (EMERALD_800[0] - EMERALD_700[0]) * local_t)
                g = int(EMERALD_700[1] + (EMERALD_800[1] - EMERALD_700[1]) * local_t)
                b = int(EMERALD_700[2] + (EMERALD_800[2] - EMERALD_700[2]) * local_t)
            
            draw.point((x, y), fill=(r, g, b))
    
    return image


def draw_islamic_pattern(image):
    """Draw elegant Islamic geometric pattern overlay"""
    overlay = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    
    # Draw delicate repeating pattern
    star_spacing = 85
    star_radius = 20
    
    for y in range(-star_spacing, SIZE + star_spacing, star_spacing):
        for x in range(-star_spacing, SIZE + star_spacing, star_spacing):
            # Calculate distance from center for fade effect
            dx = x - CENTER
            dy = y - CENTER
            distance = math.sqrt(dx * dx + dy * dy)
            fade = max(0, 1 - distance / (SIZE * 0.7))
            
            # Vary opacity based on distance
            if (x // star_spacing + y // star_spacing) % 2 == 0:
                opacity = int(13 * fade)
                draw_star(draw, (x, y), star_radius, (255, 255, 255, opacity))
            else:
                opacity = int(26 * fade)
                draw_star(draw, (x, y), star_radius * 0.6, (*GOLD, opacity))
    
    return Image.alpha_composite(image.convert('RGBA'), overlay)


def draw_star(draw, center, radius, color):
    """Draw an 8-pointed Islamic star"""
    points = []
    for i in range(8):
        angle = math.radians(i * 45 - 90)
        r = radius if i % 2 == 0 else radius * 0.5
        x = center[0] + r * math.cos(angle)
        y = center[1] + r * math.sin(angle)
        points.append((x, y))
    
    draw.polygon(points, outline=color, width=2)


def draw_surah_number_design(image, surah_number):
    """Draw surah number with beautiful ornamental design"""
    overlay = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    
    # Create multi-layer glow effect
    for i in range(25):
        glow_alpha = max(0, 50 - i * 2)
        glow_radius = 180 + i * 8
        glow_color = (*GOLD, glow_alpha)
        draw.ellipse(
            [CENTER - glow_radius, CENTER - glow_radius,
             CENTER + glow_radius, CENTER + glow_radius],
            fill=glow_color
        )
    
    # Main decorative circle with glass effect
    circle_radius = 220
    
    # Dark background with gradient effect
    for i in range(10):
        alpha = 120 - i * 8
        r = circle_radius - i * 3
        draw.ellipse(
            [CENTER - r, CENTER - r, CENTER + r, CENTER + r],
            fill=(0, 0, 0, alpha)
        )
    
    # Ornamental borders with varying golden shades
    borders = [
        (circle_radius, 5, (*GOLD, 200)),
        (circle_radius - 8, 2, (255, 255, 255, 120)),
        (circle_radius - 16, 3, (*GOLD, 150)),
        (circle_radius - 24, 1, (255, 255, 255, 80)),
        (circle_radius - 40, 2, (*GOLD, 100)),
    ]
    
    for radius, width, color in borders:
        draw.ellipse(
            [CENTER - radius, CENTER - radius,
             CENTER + radius, CENTER + radius],
            outline=color, width=width
        )
    
    # Elegant corner ornaments
    ornament_radius = circle_radius + 40
    for angle in [45, 135, 225, 315]:
        rad = math.radians(angle)
        x = CENTER + ornament_radius * math.cos(rad)
        y = CENTER + ornament_radius * math.sin(rad)
        
        # Layered star effect
        draw_star(draw, (x, y), 22, (*GOLD, 100))
        draw_star(draw, (x, y), 16, (255, 255, 255, 80))
        draw_star(draw, (x, y), 10, (*GOLD, 150))
    
    # Convert surah number to Arabic numerals
    arabic_number = _to_arabic_numerals(surah_number)
    
    # Try to load elegant font for the number
    try:
        font_paths = [
            '/usr/share/fonts/truetype/noto/NotoSansArabic-Bold.ttf',
            '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',
            '/System/Library/Fonts/Supplemental/GeezaPro.ttc',
        ]
        
        font = None
        for font_path in font_paths:
            if os.path.exists(font_path):
                font = ImageFont.truetype(font_path, 240)
                break
        
        if font is None:
            font = ImageFont.load_default()
            print("⚠️  Using default font for number")
    except Exception as e:
        print(f"⚠️  Could not load font: {e}")
        font = ImageFont.load_default()
    
    # Get text bbox for centering
    bbox = draw.textbbox((0, 0), arabic_number, font=font)
    text_width = bbox[2] - bbox[0]
    text_height = bbox[3] - bbox[1]
    
    # Position number at center
    text_x = CENTER - text_width // 2
    text_y = CENTER - text_height // 2 + 10
    
    # Multi-layer shadow for 3D depth
    for i in range(5, 0, -1):
        shadow_alpha = 30 + i * 10
        shadow_offset = i
        draw.text((text_x + shadow_offset, text_y + shadow_offset), 
                  arabic_number, font=font, fill=(0, 0, 0, shadow_alpha))
    
    # Draw the main number with gradient effect (layered)
    # Darker golden outline
    draw.text((text_x - 1, text_y - 1), arabic_number, font=font, fill=(*GOLD, 200))
    draw.text((text_x + 1, text_y + 1), arabic_number, font=font, fill=(*GOLD, 200))
    
    # Main golden number
    draw.text((text_x, text_y), arabic_number, font=font, fill=(255, 235, 150, 255))
    
    # Add subtle white highlight
    draw.text((text_x - 1, text_y - 1), arabic_number, font=font, fill=(255, 255, 255, 80))
    
    # Add "سورة" (Surah) label with elegant styling
    try:
        small_font = None
        for font_path in font_paths:
            if os.path.exists(font_path):
                small_font = ImageFont.truetype(font_path, 55)
                break
        if small_font is None:
            small_font = ImageFont.load_default()
    except:
        small_font = ImageFont.load_default()
    
    surah_label = "سورة"
    label_bbox = draw.textbbox((0, 0), surah_label, font=small_font)
    label_width = label_bbox[2] - label_bbox[0]
    label_x = CENTER - label_width // 2
    label_y = CENTER - circle_radius + 55
    
    # Label shadow
    draw.text((label_x + 2, label_y + 2), surah_label, font=small_font, fill=(0, 0, 0, 150))
    # Main label with golden accent
    draw.text((label_x, label_y), surah_label, font=small_font, fill=(*GOLD, 220))
    # Highlight
    draw.text((label_x - 1, label_y - 1), surah_label, font=small_font, fill=(255, 255, 255, 100))
    
    return Image.alpha_composite(image, overlay)


def _to_arabic_numerals(number):
    """Convert English number to Eastern Arabic numerals"""
    arabic_digits = '٠١٢٣٤٥٦٧٨٩'
    return ''.join(arabic_digits[int(d)] for d in str(number))


def draw_circular_frame(image):
    """Draw elegant ornamental frame around the design"""
    overlay = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    
    # Multiple decorative circles with varying thickness
    circles = [
        (int(SIZE * 0.46), 4, WHITE_25),
        (int(SIZE * 0.45), 2, (*GOLD, 80)),
        (int(SIZE * 0.43), 3, WHITE_20),
        (int(SIZE * 0.42), 1, (*GOLD, 60)),
        (int(SIZE * 0.38), 2, WHITE_15),
    ]
    
    for radius, width, color in circles:
        draw.ellipse(
            [CENTER - radius, CENTER - radius,
             CENTER + radius, CENTER + radius],
            outline=color, width=width
        )
    
    # Add decorative dots at cardinal points
    dot_radius = int(SIZE * 0.46)
    for angle in [0, 90, 180, 270]:
        rad = math.radians(angle)
        x = CENTER + dot_radius * math.cos(rad)
        y = CENTER + dot_radius * math.sin(rad)
        
        # Draw small golden dot
        draw.ellipse(
            [x - 6, y - 6, x + 6, y + 6],
            fill=(*GOLD, 180)
        )
        draw.ellipse(
            [x - 4, y - 4, x + 4, y + 4],
            fill=(255, 255, 255, 100)
        )
    
    return Image.alpha_composite(image, overlay)


def add_logo(image, logo_path):
    """Add app logo at the top"""
    if not os.path.exists(logo_path):
        print(f"⚠️  Logo not found at {logo_path}, skipping logo overlay")
        return image
    
    try:
        logo = Image.open(logo_path).convert('RGBA')
        
        # Resize logo to fit nicely (smaller, more subtle)
        logo_size = 120
        logo.thumbnail((logo_size, logo_size), Image.Resampling.LANCZOS)
        
        # Calculate position at top center
        logo_x = CENTER - logo.width // 2
        logo_y = int(SIZE * 0.08)
        
        # Create a circular mask for the logo
        mask = Image.new('L', (logo.width, logo.height), 0)
        mask_draw = ImageDraw.Draw(mask)
        mask_draw.ellipse([0, 0, logo.width, logo.height], fill=255)
        
        # Add subtle glow behind logo
        glow_layer = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
        glow_draw = ImageDraw.Draw(glow_layer)
        glow_radius = logo_size // 2 + 15
        
        for i in range(10):
            alpha = max(0, 25 - i * 2)
            r = glow_radius + i * 3
            glow_color = (*EMERALD_500, alpha)
            glow_draw.ellipse(
                [logo_x + logo.width // 2 - r, logo_y + logo.height // 2 - r,
                 logo_x + logo.width // 2 + r, logo_y + logo.height // 2 + r],
                fill=glow_color
            )
        
        image = Image.alpha_composite(image, glow_layer)
        
        # Paste logo with circular mask
        logo_layer = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
        logo_layer.paste(logo, (logo_x, logo_y), mask)
        
        return Image.alpha_composite(image, logo_layer)
    except Exception as e:
        print(f"⚠️  Error adding logo: {e}")
        return image


def add_text(image):
    """Add 'القرآن الكريم' (The Noble Quran) text at the bottom"""
    overlay = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    
    # Try to use Arabic font
    try:
        font_paths = [
            '/usr/share/fonts/truetype/noto/NotoSansArabic-Bold.ttf',
            '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',
            '/System/Library/Fonts/Supplemental/GeezaPro.ttc',
        ]
        
        font = None
        for font_path in font_paths:
            if os.path.exists(font_path):
                font = ImageFont.truetype(font_path, 65)
                break
        
        if font is None:
            font = ImageFont.load_default()
            print("⚠️  Arabic font not found, using default font")
    except Exception as e:
        print(f"⚠️  Could not load Arabic font: {e}")
        font = ImageFont.load_default()
    
    # Arabic text: "القرآن الكريم" (The Noble Quran)
    arabic_text = "القرآن الكريم"
    
    # Get text bbox for centering
    bbox = draw.textbbox((0, 0), arabic_text, font=font)
    text_width = bbox[2] - bbox[0]
    text_height = bbox[3] - bbox[1]
    
    # Position text at bottom
    text_x = CENTER - text_width // 2
    text_y = SIZE - int(SIZE * 0.12) - text_height // 2
    
    # Text shadow
    shadow_offset = 2
    draw.text((text_x + shadow_offset, text_y + shadow_offset), 
              arabic_text, font=font, fill=(0, 0, 0, 120))
    
    # Main text with golden color
    draw.text((text_x, text_y), arabic_text, font=font, fill=(*GOLD, 220))
    
    return Image.alpha_composite(image, overlay)


def add_headphones_icon(image):
    """Add subtle headphones icon to indicate audio playback"""
    overlay = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    
    # Position icon at bottom (above text)
    icon_center_x = CENTER
    icon_center_y = SIZE - int(SIZE * 0.20)
    icon_size = 35
    
    icon_color = WHITE_25
    
    # Headband arc
    headband_box = [
        icon_center_x - icon_size, icon_center_y - icon_size // 2,
        icon_center_x + icon_size, icon_center_y + icon_size // 2
    ]
    draw.arc(headband_box, start=180, end=0, fill=icon_color, width=3)
    
    # Left earpiece
    left_ear = [
        icon_center_x - icon_size, icon_center_y,
        icon_center_x - icon_size + 12, icon_center_y + 18
    ]
    draw.rounded_rectangle(left_ear, radius=3, outline=icon_color, width=3)
    
    # Right earpiece
    right_ear = [
        icon_center_x + icon_size - 12, icon_center_y,
        icon_center_x + icon_size, icon_center_y + 18
    ]
    draw.rounded_rectangle(right_ear, radius=3, outline=icon_color, width=3)
    
    return Image.alpha_composite(image, overlay)


def apply_final_polish(image):
    """Apply subtle effects for polish"""
    # Very subtle blur for depth
    blurred = image.filter(ImageFilter.GaussianBlur(radius=0.5))
    return Image.blend(image, blurred, 0.05)


def main():
    """Generate the Quran playback artwork for a specific surah"""
    import sys
    
    # Get surah number from command line argument, default to 1 (Al-Fatiha)
    surah_number = int(sys.argv[1]) if len(sys.argv) > 1 else 1
    
    print(f"🎨 Generating Quran playback artwork for Surah {surah_number}...")
    
    # Create base gradient background
    print("  ✓ Creating spiritual gradient background...")
    artwork = create_gradient_background()
    
    # Add Islamic pattern
    print("  ✓ Adding Islamic geometric pattern...")
    artwork = draw_islamic_pattern(artwork)
    
    # Add circular frame
    print("  ✓ Drawing circular frame...")
    artwork = draw_circular_frame(artwork)
    
    # Add surah number design (replaces book)
    print(f"  ✓ Creating surah number design ({surah_number})...")
    artwork = draw_surah_number_design(artwork, surah_number)
    
    # Add logo
    logo_path = '../assets/images/logo.png'
    if os.path.exists(logo_path):
        print("  ✓ Adding FurQan logo...")
        artwork = add_logo(artwork, logo_path)
    
    # Add Arabic text
    print("  ✓ Adding 'القرآن الكريم' text...")
    artwork = add_text(artwork)
    
    # Add headphones icon
    print("  ✓ Adding headphones icon...")
    artwork = add_headphones_icon(artwork)
    
    # Apply final polish
    print("  ✓ Applying final touches...")
    artwork = apply_final_polish(artwork)
    
    # Convert to RGB for saving
    artwork_rgb = artwork.convert('RGB')
    
    # Save the artwork with surah number in filename
    output_dir = '../assets/images/quran_artwork'
    os.makedirs(output_dir, exist_ok=True)
    
    output_path = f'{output_dir}/surah_{surah_number}.png'
    artwork_rgb.save(output_path, 'PNG', quality=95, optimize=True)
    
    print(f"\n✅ Artwork generated successfully!")
    print(f"   📁 Saved to: {output_path}")
    print(f"   📐 Size: {SIZE}x{SIZE} pixels")
    print(f"   🎨 Surah number: {surah_number}")
    
    # Also create a 512x512 version for better performance
    small_artwork = artwork_rgb.resize((512, 512), Image.Resampling.LANCZOS)
    small_output_path = f'{output_dir}/surah_{surah_number}_small.png'
    small_artwork.save(small_output_path, 'PNG', quality=95, optimize=True)
    print(f"   📁 Also saved 512x512 version to: {small_output_path}")


if __name__ == '__main__':
    main()
