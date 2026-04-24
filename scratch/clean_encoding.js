const fs = require('fs');
const path = require('path');

function walk(dir) {
    let results = [];
    const list = fs.readdirSync(dir);
    list.forEach(file => {
        file = path.join(dir, file);
        const stat = fs.statSync(file);
        if (stat && stat.isDirectory()) {
            results = results.concat(walk(file));
        } else {
            if (file.endsWith('.html')) results.push(file);
        }
    });
    return results;
}

const root = 'C:\\Users\\Admin\\OneDrive\\Desktop\\kilificreek';
const files = walk(root);

const replacements = [
    { old: /â€“/g, new: '-' },
    { old: /â€”/g, new: '--' },
    { old: /â€™/g, new: "'" },
    { old: /â€œ/g, new: '"' },
    { old: /â€/g, new: '"' },
    { old: /Â /g, new: ' ' } // Non-breaking space artifact
];

files.forEach(file => {
    let content = fs.readFileSync(file, 'utf8');
    replacements.forEach(r => {
        content = content.replace(r.old, r.new);
    });
    fs.writeFileSync(file, content, 'utf8');
    console.log(`Cleaned ${file}`);
});
