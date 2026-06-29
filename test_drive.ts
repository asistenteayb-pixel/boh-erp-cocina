import fs from 'fs';
import path from 'path';

function moveDir(src: string, dest: string) {
  if (!fs.existsSync(dest)) {
    fs.mkdirSync(dest, { recursive: true });
  }

  const items = fs.readdirSync(src);
  for (const item of items) {
    const srcPath = path.join(src, item);
    const destPath = path.join(dest, item);
    const stat = fs.statSync(srcPath);

    if (stat.isDirectory()) {
      moveDir(srcPath, destPath);
    } else {
      fs.renameSync(srcPath, destPath);
    }
  }
}

function main() {
  const src = '/raw_extracted';
  const dest = path.join(process.cwd(), 'raw_extracted');

  console.log(`Moving ${src} to ${dest}...`);
  if (fs.existsSync(src)) {
    moveDir(src, dest);
    console.log("Move completed successfully!");
    // Clean up original root dir
    try {
      fs.rmSync(src, { recursive: true, force: true });
      console.log("Cleaned up original container root dir.");
    } catch (e) {
      console.log("Minor issue cleaning up container root, can be ignored:", e);
    }
  } else {
    console.log("Source directory not found.");
  }
}

main();
