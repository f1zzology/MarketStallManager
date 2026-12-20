// Regenerates docs/milestone-3/flows/us-*-wireframe-flow.svg.
// Reuses the exact wireframe screens, so a flow can never show an old screen.
// Run: node tools/flow-diagrams.js
const fs = require('fs');
const path = require('path');
const { screens } = require('./wireframes');

const ROOT = path.join(__dirname, '..', 'docs', 'milestone-3');
const SCALE = 0.6;
const THUMB_W = 360 * SCALE;   // 216
const THUMB_H = 640 * SCALE;   // 384
const GAP = 84;
const STEP_H = THUMB_H + GAP;  // 468
const COL_X = 40;
const NOTE_X = 300;
const WIDTH = 840;

const esc = s => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;');

function thumb(screen, x, y, { dim = false } = {}) {
  let inner = screens[screen];
  if (!inner) throw new Error('unknown screen: ' + screen);
  // strip the outer <svg> wrapper so the screen scales into the sheet
  inner = inner.replace(/^[\s\S]*?<svg[^>]*>/, '').replace(/<\/svg>\s*$/, '');
  return `<g transform="translate(${x},${y}) scale(${SCALE})">${inner}</g>`;
}

function sheet({ title, subtitle, steps }) {
  const height = 110 + steps.length * STEP_H;
  let body = '';
  steps.forEach((step, i) => {
    const y = 100 + i * STEP_H;
    body += `<text x="${COL_X}" y="${y - 12}" font-size="11" font-weight="bold" fill="#555">${i + 1}. ${esc(step.label)}</text>\n`;
    if (step.end) {
      body += `<rect x="${COL_X}" y="${y + 10}" width="${THUMB_W}" height="56" rx="28" fill="#fff" stroke="#111" stroke-width="1.6"/>
  <text x="${COL_X + THUMB_W / 2}" y="${y + 34}" font-size="11" font-weight="bold" text-anchor="middle" fill="#111">END</text>
  <text x="${COL_X + THUMB_W / 2}" y="${y + 50}" font-size="10" text-anchor="middle" fill="#111">${esc(step.end)}</text>
`;
    } else {
      body += thumb(step.screen, COL_X, y) + '\n';
    }

    // annotation to the right of the thumbnail
    let noteY = y + 26;
    if (step.note) {
      for (const line of step.note) {
        body += `<text x="${NOTE_X}" y="${noteY}" font-size="11" fill="#111">${esc(line)}</text>\n`;
        noteY += 16;
      }
      noteY += 4;
    }
    if (step.rules && step.rules.length) {
      const h = step.rules.length * 15 + 22;
      body += `<rect x="${NOTE_X}" y="${noteY}" width="${WIDTH - NOTE_X - 40}" height="${h}" rx="5" fill="#fff" stroke="#777" stroke-dasharray="4 3"/>
`;
      body += `<text x="${NOTE_X + 12}" y="${noteY + 17}" font-size="9" font-weight="bold" fill="#555">RULES CHECKED (lib/service)</text>\n`;
      step.rules.forEach((r, j) => {
        body += `<text x="${NOTE_X + 12}" y="${noteY + 32 + j * 15}" font-size="9" fill="#333">${esc(r)}</text>\n`;
      });
      noteY += h + 10;
    }
    if (step.error) {
      body += `<rect x="${NOTE_X}" y="${noteY}" width="${WIDTH - NOTE_X - 40}" height="62" rx="5" fill="#fff" stroke="#333" stroke-dasharray="4 3"/>
`;
      body += `<text x="${NOTE_X + 12}" y="${noteY + 15}" font-size="9" font-weight="bold" fill="#555">ERROR PATH</text>\n`;
      body += `<text x="${NOTE_X + 12}" y="${noteY + 30}" font-size="9" fill="#333">${esc(step.error[0])}</text>\n`;
      if (step.error[1]) body += `<text x="${NOTE_X + 12}" y="${noteY + 42}" font-size="9" fill="#333">${esc(step.error[1])}</text>\n`;
      body += `<text x="${NOTE_X + 12}" y="${noteY + 55}" font-size="9" font-style="italic" fill="#777">stays on this screen, nothing saved</text>\n`;
    }

    // arrow to the next step, label beside the line so it never runs into a title
    if (i < steps.length - 1) {
      body += `<path d="M ${COL_X + THUMB_W / 2} ${y + THUMB_H + 8} L ${COL_X + THUMB_W / 2} ${y + STEP_H - 26}" fill="none" stroke="#111" stroke-width="1.6" marker-end="url(#head)"/>
  <text x="${COL_X + THUMB_W / 2 + 14}" y="${y + THUMB_H + 48}" font-size="11" fill="#111">${esc(step.next || '')}</text>
`;
    }
  });

  return `<svg xmlns="http://www.w3.org/2000/svg" width="${WIDTH}" height="${height}" viewBox="0 0 ${WIDTH} ${height}" font-family="Helvetica, Arial, sans-serif">
<rect width="${WIDTH}" height="${height}" fill="#fff"/>
<defs>
 <marker id="head" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">
   <path d="M 0 0 L 10 5 L 0 10 z" fill="#111"/>
 </marker>
</defs>
<text x="24" y="32" font-size="16" font-weight="bold" fill="#111">${esc(title)}</text>
<text x="24" y="52" font-size="11" fill="#555">${esc(subtitle)}</text>
${body}</svg>
`;
}

const flows = {
  'us-1-wireframe-flow': {
    title: 'US-1 — Manage products',
    subtitle: 'Add, view, edit price, delete. Numbered screens; arrows carry the user action.',
    steps: [
      {
        label: 'ProductListScreen',
        screen: 'product-list-screen',
        next: 'tap "Add product"',
      },
      {
        label: 'ProductFormScreen (add)',
        screen: 'product-form-screen',
        next: 'tap "Save" with valid input',
        note: ['No id field: the service generates a UUID.', 'No threshold field: 30% of capacity.'],
        rules: ['addProduct: name not blank', 'addProduct: price > 0', 'addProduct: capacity > 0'],
        error: ['duplicate name or bad value → message above form'],
      },
      {
        label: 'ProductDetailScreen',
        screen: 'product-detail-screen',
        next: 'tap "Edit product"',
        note: ['New product is saved and opens its detail.'],
      },
      {
        label: 'ProductFormScreen (edit)',
        screen: 'product-form-edit-screen',
        next: 'tap "Save" with a valid price',
        note: ['Only the price is editable in this milestone.'],
        rules: ['changePrice: price > 0'],
        error: ['price <= 0 → "Product price must be greater than zero"'],
      },
      {
        label: 'DeleteProductDialog',
        screen: 'delete-product-dialog',
        next: 'tap "Delete" to confirm',
        note: ['Cancel returns to the detail screen.'],
        rules: ['deleteProduct: removes the product only'],
      },
      { end: 'product deleted, past sales kept', label: 'End' },
    ],
  },
  'us-2-wireframe-flow': {
    title: 'US-2 — Track stock quantities',
    subtitle: 'The low-stock warning comes from capacity, not from a number typed by hand.',
    steps: [
      {
        label: 'ProductListScreen',
        screen: 'product-list-screen',
        next: 'tap "Low stock"',
        note: ['Each tile shows "8 of 40 · 20%" and a LOW STOCK badge.'],
      },
      {
        label: 'LowStockScreen',
        screen: 'low-stock-screen',
        next: 'tap a row',
        note: ['The list is InventoryService.lowStockProducts().'],
        rules: ['StockItem.isLowStock: quantity <= ceil(capacity * 30 / 100)'],
      },
      {
        label: 'ProductDetailScreen',
        screen: 'product-detail-screen',
        next: 'tap "Restock"',
        note: ['Stock, capacity, warn line and delivery history.'],
      },
      {
        label: 'RestockScreen',
        screen: 'restock-screen',
        next: 'tap "Confirm restock" when the preview is valid',
        note: ['The preview shows the resulting stock against capacity.'],
        rules: ['restock: quantity > 0', 'restock: stock + quantity <= capacity'],
        error: ['over capacity → "Restocking would exceed shelf capacity"'],
      },
      { end: 'stock raised, delivery in history', label: 'End' },
    ],
  },
  'us-3-wireframe-flow': {
    title: 'US-3 — Record sales and daily revenue',
    subtitle: 'Price is captured at the moment of sale, so later edits never rewrite history.',
    steps: [
      {
        label: 'ProductListScreen',
        screen: 'product-list-screen',
        next: 'tap "Sell"',
      },
      {
        label: 'SellScreen',
        screen: 'sell-screen',
        next: 'tap "Confirm sale"',
        note: ['Total preview = quantity x price at sale time.'],
        rules: ['sell: quantity > 0', 'takeFromStock: quantity <= stock on hand'],
        error: ['oversell → "Not enough stock ... 99 requested, 8 on hand"'],
      },
      {
        label: 'Sale recorded → DailySalesScreen',
        screen: 'daily-sales-screen',
        note: ['Stock is already reduced and dayTotalInCents() includes the sale.', 'Reached again later by tapping "Revenue" in the bottom bar.'],
        rules: ['SalesService.dayTotalInCents(day)', 'SaleRecord.totalInCents = quantity * unitPriceInCents'],
      },
      { end: 'stock down, revenue up', label: 'End' },
    ],
  },
};

for (const [name, flow] of Object.entries(flows)) {
  fs.writeFileSync(path.join(ROOT, 'flows', name + '.svg'), sheet(flow));
  console.log('wrote flows/' + name + '.svg');
}
