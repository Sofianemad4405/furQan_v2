#!/usr/bin/env python3
"""
Generate Adhan Notification Artwork for FurQan App
Creates a beautiful 1024x1024 PNG with Islamic design and app branding
Matches the emerald/teal/cyan color palette and glassy design style
"""

from PIL import Image, ImageDraw, ImageFont, ImageFilter
import math
import os

# FurQan App Color Palette
EMERALD_500 = (16, 185, 129)     # #10B981
EMERALD_600 = (5, 150, 105)      # #059669
EMERALD_700 = (4, 120, 87)       # #047857
TEAL_500 = (20, 184, 166)        # #14B8A6
TEAL_600 = (13, 148, 136)        # #0D9488
CYAN_500 = (6, 182, 212)         # #06B6D4
CYAN_600 = (8, 145, 178)         # #0891B2
CYAN_950 = (8, 51, 68)           # #083344

# Design Constants
SIZE = 1024
CENTER = SIZE // 2
WHITE = (255, 255, 255)
WHITE_10 = (255, 255, 255, 26)   # white with 10% opacity
WHITE_20 = (255, 255, 255, 51)   # white with 20% opacity
WHITE_80 = (255, 255, 255, 204)  # white with 80% opacity


def create_gradient_background():
    """Create a smooth gradient from emerald to cyan for dark theme"""
    image = Image.new('RGB', (SIZE, SIZE))
    draw = ImageDraw.Draw(image)
    
    # Create diagonal gradient
    for y in range(SIZE):
        for x in range(SIZE):
            # Calculate position (0.0 to 1.0) along diagonal
            t = (x + y) / (SIZE * 2)
            
            # Interpolate between emerald-600 and cyan-600
            r = int(EMERALD_600[0] + (CYAN_600[0] - EMERALD_600[0]) * t)
            g = int(EMERALD_600[1] + (CYAN_600[1] - EMERALD_600[1]) * t)
            b = int(EMERALD_600[2] + (CYAN_600[2] - EMERALD_600[2]) * t)
            
            draw.point((x, y), fill=(r, g, b))
    
    return image


def draw_islamic_pattern(image):
    """Draw subtle Islamic geometric pattern overlay"""
    overlay = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    
    # Draw repeating 8-pointed stars
    star_spacing = 80
    star_radius = 20
    
    for y in range(0, SIZE + star_spacing, star_spacing):
        for x in range(0, SIZE + star_spacing, star_spacing):
            draw_star(draw, (x, y), star_radius, WHITE_10)
    
    return Image.alpha_composite(image.convert('RGBA'), overlay)


def draw_star(draw, center, radius, color):
    """Draw an 8-pointed Islamic star"""
    points = []
    for i in range(8):
        angle = math.radians(i * 45)
        r = radius if i % 2 == 0 else radius * 0.5
        x = center[0] + r * math.cos(angle)
        y = center[1] + r * math.sin(angle)
        points.append((x, y))
    
    draw.polygon(points, outline=color, width=2)


def draw_ornamental_frame(image):
    """Draw elegant ornamental border frame"""
    overlay = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    
    margin = int(SIZE * 0.05)  # 5% margin
    
    # Outer frame with rounded corners
    outer_bbox = [margin, margin, SIZE - margin, SIZE - margin]
    draw.rounded_rectangle(outer_bbox, radius=40, outline=WHITE_20, width=4)
    
    # Inner frame
    inner_margin = margin + 15
    inner_bbox = [inner_margin, inner_margin, SIZE - inner_margin, SIZE - inner_margin]
    draw.rounded_rectangle(inner_bbox, radius=30, outline=WHITE_20, width=3)
    
    # Corner ornaments
    corner_size = 60
    draw_corner_ornament(draw, margin, margin, corner_size, 'top-left')
    draw_corner_ornament(draw, SIZE - margin, margin, corner_size, 'top-right')
    draw_corner_ornament(draw, margin, SIZE - margin, corner_size, 'bottom-left')
    draw_corner_ornament(draw, SIZE - margin, SIZE - margin, corner_size, 'bottom-right')
    
    return Image.alpha_composite(image, overlay)


def draw_corner_ornament(draw, x, y, size, position):
    """Draw decorative corner ornament"""
    offset = size // 3
    
    if position == 'top-left':
        # Small decorative lines
        draw.line([(x + offset, y), (x + offset, y + size)], fill=WHITE_20, width=2)
        draw.line([(x, y + offset), (x + size, y + offset)], fill=WHITE_20, width=2)
    elif position == 'top-right':
        draw.line([(x - offset, y), (x - offset, y + size)], fill=WHITE_20, width=2)
        draw.line([(x, y + offset), (x - size, y + offset)], fill=WHITE_20, width=2)
    elif position == 'bottom-left':
        draw.line([(x + offset, y), (x + offset, y - size)], fill=WHITE_20, width=2)
        draw.line([(x, y - offset), (x + size, y - offset)], fill=WHITE_20, width=2)
    elif position == 'bottom-right':
        draw.line([(x - offset, y), (x - offset, y - size)], fill=WHITE_20, width=2)
        draw.line([(x, y - offset), (x - size, y - offset)], fill=WHITE_20, width=2)


def draw_central_design(image):
    """Draw central design elements"""
    overlay = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    
    # Central glassy circle for logo
    circle_radius = 180
    
    # Outer glow
    for i in range(10):
        alpha = max(0, 40 - i * 4)
        glow_radius = circle_radius + 20 + (i * 8)
        glow_color = (*EMERALD_500, alpha)
        draw.ellipse(
            [CENTER - glow_radius, CENTER - glow_radius,
             CENTER + glow_radius, CENTER + glow_radius],
            fill=glow_color
        )
    
    # Main glassy circle background
    glassy_bg = (0, 0, 0, 80)  # semi-transparent black
    draw.ellipse(
        [CENTER - circle_radius, CENTER - circle_radius,
         CENTER + circle_radius, CENTER + circle_radius],
        fill=glassy_bg
    )
    
    # Circle border
    draw.ellipse(
        [CENTER - circle_radius, CENTER - circle_radius,
         CENTER + circle_radius, CENTER + circle_radius],
        outline=WHITE_20, width=4
    )
    
    # Inner circle
    inner_radius = circle_radius - 15
    draw.ellipse(
        [CENTER - inner_radius, CENTER - inner_radius,
         CENTER + inner_radius, CENTER + inner_radius],
        outline=WHITE_10, width=2
    )
    
    return Image.alpha_composite(image, overlay)


def add_logo(image, logo_path):
    """Add app logo in the center"""
    if not os.path.exists(logo_path):
        print(f"⚠️  Logo not found at {logo_path}, skipping logo overlay")
        return image
    
    try:
        logo = Image.open(logo_path).convert('RGBA')
        
        # Resize logo to fit in circle (max 280x280)
        logo_size = 280
        logo.thumbnail((logo_size, logo_size), Image.Resampling.LANCZOS)
        
        # Calculate position to center logo
        logo_x = CENTER - logo.width // 2
        logo_y = CENTER - logo.height // 2
        
        # Create a new layer for the logo with white background
        logo_layer = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
        logo_layer.paste(logo, (logo_x, logo_y), logo)
        
        return Image.alpha_composite(image, logo_layer)
    except Exception as e:
        print(f"⚠️  Error adding logo: {e}")
        return image


def add_text(image):
    """Add 'الأذان' (Adhan) text at the bottom"""
    overlay = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    
    # Try to use Arabic font, fallback to default
    try:
        # Common Arabic font locations on Linux
        font_paths = [
            '/usr/share/fonts/truetype/noto/NotoSansArabic-Bold.ttf',
            '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',
            '/System/Library/Fonts/Supplemental/GeezaPro.ttc',  # macOS
        ]
        
        font = None
        for font_path in font_paths:
            if os.path.exists(font_path):
                font = ImageFont.truetype(font_path, 90)
                break
        
        if font is None:
            font = ImageFont.load_default()
            print("⚠️  Arabic font not found, using default font")
    except Exception as e:
        print(f"⚠️  Could not load Arabic font: {e}")
        font = ImageFont.load_default()
    
    # Arabic text: "الأذان" (Adhan)
    arabic_text = "الأذان"
    
    # Get text bbox for centering
    bbox = draw.textbbox((0, 0), arabic_text, font=font)
    text_width = bbox[2] - bbox[0]
    text_height = bbox[3] - bbox[1]
    
    # Position text at bottom with some margin
    text_x = CENTER - text_width // 2
    text_y = SIZE - int(SIZE * 0.15) - text_height // 2
    
    # Text shadow for depth
    shadow_offset = 3
    draw.text((text_x + shadow_offset, text_y + shadow_offset), 
              arabic_text, font=font, fill=(0, 0, 0, 100))
    
    # Main text
    draw.text((text_x, text_y), arabic_text, font=font, fill=WHITE_80)
    
    return Image.alpha_composite(image, overlay)


def apply_subtle_blur(image):
    """Apply very subtle blur to pattern for depth"""
    # Create a copy of the image
    blurred = image.filter(ImageFilter.GaussianBlur(radius=1))
    
    # Blend with original for subtle effect (90% original, 10% blurred)
    return Image.blend(image, blurred, 0.1)


def main():
    """Generate the Adhan notification artwork"""
    print("🎨 Generating Adhan notification artwork...")
    
    # Create base gradient background
    print("  ✓ Creating gradient background...")
    artwork = create_gradient_background()
    
    # Add Islamic pattern
    print("  ✓ Adding Islamic geometric pattern...")
    artwork = draw_islamic_pattern(artwork)
    
    # Add ornamental frame
    print("  ✓ Drawing ornamental frame...")
    artwork = draw_ornamental_frame(artwork)
    
    # Add central design
    print("  ✓ Creating central design...")
    artwork = draw_central_design(artwork)
    
    # Add logo if available
    logo_path = '../assets/images/logo.png'
    if os.path.exists(logo_path):
        print("  ✓ Adding FurQan logo...")
        artwork = add_logo(artwork, logo_path)
    
    # Add Arabic text
    print("  ✓ Adding 'الأذان' text...")
    artwork = add_text(artwork)
    
    # Apply subtle finishing effects
    print("  ✓ Applying final touches...")
    artwork = apply_subtle_blur(artwork)
    
    # Convert back to RGB for saving as PNG
    artwork_rgb = artwork.convert('RGB')
    
    # Save the artwork
    output_path = '../assets/images/adhan_notification_artwork.png'
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    artwork_rgb.save(output_path, 'PNG', quality=95, optimize=True)
    
    print(f"\n✅ Artwork generated successfully!")
    print(f"   📁 Saved to: {output_path}")
    print(f"   📐 Size: {SIZE}x{SIZE} pixels")
    print(f"   🎨 Optimized for dark theme notifications")
    
    # Also create a smaller 512x512 version for better performance
    small_artwork = artwork_rgb.resize((512, 512), Image.Resampling.LANCZOS)
    small_output_path = '../assets/images/adhan_notification_artwork_small.png'
    small_artwork.save(small_output_path, 'PNG', quality=95, optimize=True)
    print(f"   📁 Also saved 512x512 version to: {small_output_path}")


if __name__ == '__main__':
    main()
