import os
import re

replacements = {
    'é': 'é',
    'à': 'à',
    'ê': 'ê',
    'û': 'û',
    'î': 'î',
    'É': 'É',
    'à': 'à',
    'ô': 'ô',
    'è': 'è',
    'ë': 'ë',
    'ç': 'ç',
    'Ã': 'à',  # Dangerous if solo, but often used for 'à'
    '•': '•',
    '⚡': '⚡',
    '✅': '✅',
    '❌': '❌',
    'é': 'é', # User specifically mentioned this
    'Années': 'Années',
    'expérience': 'expérience',
}

# Specific fix for the 'Ã' followed by space or end of line or specific characters
# Often 'à' is 'à '
# 'Ã' alone is very likely 'à' in this codebase context

def fix_content(content):
    # First, handle the most specific ones
    for old, new in replacements.items():
        if old == 'Ã': continue 
        content = content.replace(old, new)
    
    # Handle 'Ã' if it's still there and looks like it should be 'à'
    # In this codebase, 'Ã' followed by a space or a common letter is almost always 'à'
    # But let's be careful and only replace it if it's likely an artifact
    content = content.replace('à', 'à ')
    
    return content

root_dir = r'c:\Users\Omag\Desktop\Dokira 2.0'
extensions = ('.html', '.js', '.css', '.py')

for root, dirs, files in os.walk(root_dir):
    for file in files:
        if file.endswith(extensions):
            path = os.path.join(root, file)
            try:
                with open(path, 'r', encoding='utf-8') as f:
                    content = f.read()
                
                new_content = fix_content(content)
                
                if new_content != content:
                    with open(path, 'w', encoding='utf-8') as f:
                        f.write(new_content)
                    print(f"Fixed: {path}")
            except Exception as e:
                print(f"Error on {path}: {e}")

print("Global fix completed.")
