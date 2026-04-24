import os

def fix_encoding(filepath):
    with open(filepath, 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()
    
    # Replace common smart characters that cause issues
    replacements = {
        '\u2019': "'", # Smart quote
        '\u2018': "'", # Smart quote left
        '\u201c': '"', # Smart double quote left
        '\u201d': '"', # Smart double quote right
        '\u2013': '-', # en dash
        '\u2014': '-', # em dash
        '\ufffd': "'", # replacement char (often a quote)
    }
    
    for old, new in replacements.items():
        content = content.replace(old, new)
    
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)

root = r'C:\Users\Admin\OneDrive\Desktop\kilificreek'
for dirpath, dirnames, filenames in os.walk(root):
    for filename in filenames:
        if filename.endswith('.html'):
            fix_encoding(os.path.join(dirpath, filename))
