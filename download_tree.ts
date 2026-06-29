import fs from 'fs';
import path from 'path';

// Known initial root mappings
const ROOT_MAPPING = {
  "api": "1_opZIEoeZqOI0KZPmO7te61rxLkhMTE0",
  "config": "1ZoiR8oTJ8AO1tyn0PovwQhoVJs7TXTjA",
  "controllers": "1t0Gv6dg4-6ypQgAZVh7uz6gYCriPZlIR",
  "models": "1qPrOCe1Vin1GkpwLH4Iz2oBWLB-9SR6T",
  "public": "1cbC9NMr57G3Zxg-j7_9dAZZ9ygZN9ffx",
  "BOH_Operativo_Documentacion.docx": "1febPqR37bsCwwT7rxg1XfDx2mQh3-3KK",
  "database_schema.sql": "1p3P-LRCW1zmhA2oqxqP9mB1HHekE5X9w",
  "export_products_json.py": "16j2hdc12O00mc9bsveTVzP6ZdJp6hnfW",
  "generate_doc.py": "1KIDbTDlkvvBU9s8egyFkBgpaVemUM8gK",
  "generate_seed.py": "1X1a0kRheLTACQKB3hska96mC8XmfcKlS",
  "index.php": "1Ol2hBIhHwBfl8SXW-73xJ2pJ-Dv-CBeb",
  "install.py": "14pyiqbWSN7fzsXQxmqPB7ph4jN4gdlSz",
  "migration_v19.sql": "1tTO-CzVLuQyQgt7l8QsWtfusESekjIMZ",
  "migration_v20.sql": "1edh0LiifPbzzsCev-9PkvHn3MvzZJ2Nb",
  "mock_server.py": "1KF427c8tOps0yAYxve2Nq-n-b8R3-3RG",
  "seed_full_catalog.sql": "1G89hdVs879ziv204pkQyH97bnwlSITyW",
  "seed_products.json": "1BlAeayfQWq-zLY9yFGqHHrWqjroZRoeB"
};

const BASE_DIR = '/raw_extracted';

async function fetchFolderHTML(folderId: string): Promise<string | null> {
  const url = `https://drive.google.com/drive/folders/${folderId}`;
  try {
    const res = await fetch(url, {
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
        'Accept-Language': 'en-US,en;q=0.9',
      }
    });
    if (!res.ok) {
      console.error(`Failed to fetch HTML for folder ${folderId}: ${res.statusText}`);
      return null;
    }
    return await res.text();
  } catch (err) {
    console.error(`Error fetching folder ${folderId}:`, err);
    return null;
  }
}

function parseItemsFromHTML(html: string): { name: string; id: string; isFolder: boolean }[] {
  // Extract data-tooltips/aria-labels and data-ids
  // Let's do a more robust pairing: We notice that in Google Drive list view, 
  // each item has its own row, and within this row, there's a `data-id` and a `data-tooltip` containing the file/folder name.
  // We can locate all occurrences of a valid Drive ID (length 33-45, alphanumeric with dashes/underscores)
  // and search +/- 1500 chars for a data-tooltip or aria-label that represents a filename or folder name.
  
  const regexId = /data-id="([a-zA-Z0-9_-]{28,45})"/g;
  let match;
  const ids: string[] = [];
  while ((match = regexId.exec(html)) !== null) {
    const id = match[1];
    if (id !== 'UnmaskedResourceErrorsCapture' && !id.includes('google') && !id.includes('API_') && !ids.includes(id)) {
      ids.push(id);
    }
  }

  const items: { name: string; id: string; isFolder: boolean }[] = [];

  for (const id of ids) {
    let index = 0;
    while ((index = html.indexOf(id, index)) !== -1) {
      const chunk = html.substring(Math.max(0, index - 1500), Math.min(html.length, index + 1500));
      
      // Let's search inside the chunk for aria-label="name ..." or data-tooltip="name ..."
      // Format: data-tooltip="foo.py Text" or aria-label="foo.py Text Shared"
      // Folder Format: data-tooltip="foo Shared folder" or aria-label="foo Shared folder"
      const tooltipMatch = chunk.match(/data-tooltip="([^"]+)"/);
      const ariaMatch = chunk.match(/aria-label="([^"]+)"/);
      
      const label = (tooltipMatch ? tooltipMatch[1] : (ariaMatch ? ariaMatch[1] : ''));
      if (label && !label.includes('Sort') && !label.includes('Dismiss') && !label.includes('More actions') && !label.includes('Download') && !label.includes('Learn More')) {
        // Clean the name and determine if folder or file
        let isFolder = false;
        let cleanedName = label.split('\n')[0].replace(' Shared folder', '').replace(' Folder', '');
        
        if (label.includes('Shared folder') || label.includes('folder')) {
          isFolder = true;
          cleanedName = cleanedName.replace(' Shared', '');
        } else {
          // It's a file. Let's strip standard type labels like " SQL", " Text", " Microsoft Word", " Unknown", " Shared"
          cleanedName = cleanedName
            .replace(' SQL', '')
            .replace(' Text', '')
            .replace(' Microsoft Word', '')
            .replace(' Unknown', '')
            .replace(' Shared', '')
            .trim();
        }

        if (cleanedName && !items.some(it => it.id === id)) {
          items.push({ name: cleanedName, id, isFolder });
          break;
        }
      }
      index += id.length;
    }
  }

  return items;
}

async function downloadFileContent(id: string, name: string): Promise<string | Buffer | null> {
  const url = `https://drive.google.com/uc?id=${id}&export=download`;
  try {
    const response = await fetch(url, {
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
      }
    });

    if (!response.ok) {
      console.error(`Failed to download file ${name} (${id}): HTTP ${response.status}`);
      return null;
    }

    if (name.endsWith('.docx') || name.endsWith('.xlsx') || name.endsWith('.zip')) {
      const arrayBuffer = await response.arrayBuffer();
      return Buffer.from(arrayBuffer);
    } else {
      const text = await response.text();
      // Handle virus confirmation if any
      if (text.includes('confirm=') && text.includes('id=')) {
        const confirmMatch = text.match(/confirm=([a-zA-Z0-9_-]+)/);
        if (confirmMatch) {
          const confirmToken = confirmMatch[1];
          const confirmUrl = `https://drive.google.com/uc?id=${id}&export=download&confirm=${confirmToken}`;
          const confirmResponse = await fetch(confirmUrl);
          if (name.endsWith('.docx') || name.endsWith('.xlsx')) {
            const arr = await confirmResponse.arrayBuffer();
            return Buffer.from(arr);
          }
          return await confirmResponse.text();
        }
      }
      return text;
    }
  } catch (err) {
    console.error(`Error downloading file ${name}:`, err);
    return null;
  }
}

async function processFolder(folderId: string, currentLocalPath: string) {
  console.log(`\n--- Processing Google Drive folder ${folderId} -> ${currentLocalPath} ---`);
  
  if (!fs.existsSync(currentLocalPath)) {
    fs.mkdirSync(currentLocalPath, { recursive: true });
  }

  const html = await fetchFolderHTML(folderId);
  if (!html) {
    console.log(`Could not fetch HTML for folder ${folderId}`);
    return;
  }

  const items = parseItemsFromHTML(html);
  console.log(`Found ${items.length} items inside foldered layout:`);
  console.log(items);

  for (const item of items) {
    const itemPath = path.join(currentLocalPath, item.name);
    if (item.isFolder) {
      // Recurse
      await processFolder(item.id, itemPath);
    } else {
      // It's a file. Download it.
      const content = await downloadFileContent(item.id, item.name);
      if (content !== null) {
        fs.writeFileSync(itemPath, content);
        console.log(`Saved file: ${itemPath}`);
      } else {
        console.log(`Failed to retrieve content for file: ${item.name}`);
      }
    }
  }
}

async function run() {
  console.log("Starting full workspace code extraction...");
  
  // 1. Process root elements from ROOT_MAPPING directly to ensure we don't miss anything
  const filesToDownload = Object.entries(ROOT_MAPPING).filter(([name, id]) => {
    return !['api', 'config', 'controllers', 'models', 'public'].includes(name);
  });

  if (!fs.existsSync(BASE_DIR)) {
    fs.mkdirSync(BASE_DIR, { recursive: true });
  }

  console.log("Downloading root level files...");
  for (const [name, id] of filesToDownload) {
    const itemPath = path.join(BASE_DIR, name);
    const content = await downloadFileContent(id, name);
    if (content !== null) {
      fs.writeFileSync(itemPath, content);
      console.log(`Saved root file: ${itemPath}`);
    }
  }

  // 2. Process root level directories and recurse
  const foldersToProcess = Object.entries(ROOT_MAPPING).filter(([name, id]) => {
    return ['api', 'config', 'controllers', 'models', 'public'].includes(name);
  });

  for (const [name, id] of foldersToProcess) {
    const folderPath = path.join(BASE_DIR, name);
    await processFolder(id, folderPath);
  }

  console.log("\n*** COMPLETE! All files in directory hierarchy have been extracted to /raw_extracted ***");
}

run().catch(console.error);
