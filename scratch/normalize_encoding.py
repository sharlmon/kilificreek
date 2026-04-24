import os

def normalize_to_utf8(filepath):
    try:
        # Try reading as UTF-16 first if it looks like what the tool reported
        with open(filepath, 'rb') as f:
            raw = f.read()
        
        # If it's UTF-16 LE with BOM
        if raw.startswith(b'\xff\xfe'):
            content = raw.decode('utf-16')
        elif raw.startswith(b'\xfe\xff'):
            content = raw.decode('utf-16-be')
        else:
            # Try UTF-8
            try:
                content = raw.decode('utf-8')
            except UnicodeDecodeError:
                # Fallback to latin-1
                content = raw.decode('latin-1')
        
        # Clean smart characters
        replacements = {
            '\u2019': "'",
            '\u2018': "'",
            '\u201c': '"',
            '\u201d': '"',
            '\u2013': '-',
            '\u2014': '-',
        }
        for old, new in replacements.items():
            content = content.replace(old, new)
            
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        print(f"Fixed {filepath}")
    except Exception as e:
        print(f"Error fixing {filepath}: {e}")

root = r'C:\Users\Admin\OneDrive\Desktop\kilificreek'
for dirpath, dirnames, filenames in os.walk(root):
    for filename in filenames:
        if filename.endswith('.html'):
            normalize_to_utf8(os.path.join(dirpath, filename))
