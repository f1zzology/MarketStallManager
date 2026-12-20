// Regenerates docs/milestone-3/wireframes/*.svg and docs/milestone-3/flows/*.svg
// from the class names and rules actually in lib/. Run: node tools/wireframes.js
const fs = require('fs');
const path = require('path');

const ROOT = path.join(__dirname, '..', 'docs', 'milestone-3');
const W = 360, H = 640;

// Sample data matches lib/main.dart: capacity + 30% warn line, no manual id,
// no manual threshold. Stock 8 of 40 warns at ceil(40*30/100)=12.
const P1 = { name: 'Coca-Cola Can', price: 1.5, cap: 40, qty: 8 };
const P2 = { name: 'Lays Chips', price: 2.0, cap: 24, qty: 2 };
const P3 = { name: 'Water Bottle', price: 1.0, cap: 30, qty: 19 };
const thr = p => Math.ceil((p.cap * 30) / 100);
const pct = p => Math.round((p.qty / p.cap) * 100);
const low = p => p.qty <= thr(p);
const money = n => '$' + n.toFixed(2);

function frame(body, opts = {}) {
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" font-family="Helvetica, Arial, sans-serif">
  <rect x="0.5" y="0.5" width="359" height="639" rx="8" fill="#fff" stroke="#333"/>
  <text x="16" y="20" font-size="10" fill="#333">9:41</text>
  <rect x="300" y="12" width="18" height="8" rx="2" fill="none" stroke="#333"/>
  <line x1="0" y1="30" x2="360" y2="30" stroke="#ddd"/>
${opts.dim ? '  <rect x="0" y="0" width="360" height="640" rx="8" fill="#000" opacity="0.12"/>\n' : ''}${body}
</svg>
`;
}

function appBar(title, { back = false, right = null, sub = null } = {}) {
  let s = '';
  if (back) {
    s += `  <line x1="16" y1="52" x2="28" y2="44" stroke="#333" stroke-width="2"/>
  <line x1="16" y1="52" x2="28" y2="60" stroke="#333" stroke-width="2"/>
`;
  }
  s += `  <text x="${back ? 40 : 16}" y="57" font-size="15" font-weight="bold" fill="#333">${title}</text>\n`;
  if (sub) s += `  <text x="${back ? 40 : 16}" y="70" font-size="9" fill="#777">${sub}</text>\n`;
  if (right) {
    s += `  <rect x="264" y="42" width="80" height="24" rx="4" fill="#fff" stroke="#333"/>
  <text x="304" y="58" font-size="11" text-anchor="middle" fill="#333">${right}</text>
`;
  }
  s += `  <line x1="0" y1="74" x2="360" y2="74" stroke="#ddd"/>\n`;
  return s;
}

function bottomNav(active) {
  const items = ['Products', 'Revenue', 'Low stock'];
  const x = [60, 180, 300];
  let s = `  <line x1="0" y1="570" x2="360" y2="570" stroke="#ddd"/>\n`;
  items.forEach((label, i) => {
    const on = i === active;
    s += `  <circle cx="${x[i]}" cy="596" r="6" fill="${on ? '#333' : 'none'}" stroke="${on ? '#333' : '#777'}"/>
  <text x="${x[i]}" y="620" font-size="10" text-anchor="middle" fill="${on ? '#333' : '#777'}">${label}</text>
`;
  });
  return s;
}

function label(text, y) {
  return `  <text x="16" y="${y}" font-size="10" font-weight="bold" fill="#555">${text}</text>\n`;
}

function field(y, value, { error = false, hint = null } = {}) {
  let s = `  <rect x="16" y="${y}" width="328" height="38" rx="4" fill="#fff" stroke="#333"${error ? ' stroke-width="2"' : ''}/>
  <text x="28" y="${y + 24}" font-size="12" fill="${value ? '#333' : '#999'}">${value || 'tap to enter'}</text>
`;
  if (hint) s += `  <text x="16" y="${y + 54}" font-size="9" fill="#777">${hint}</text>\n`;
  return s;
}

function banner(y, lines) {
  let s = `  <rect x="16" y="${y}" width="328" height="${14 * lines.length + 24}" rx="4" fill="#fff" stroke="#333" stroke-dasharray="4 3"/>
  <line x1="28" y1="${y + 15}" x2="40" y2="${y + 15}" stroke="#333" stroke-width="2" transform="rotate(45 34 ${y + 15})"/>
  <line x1="28" y1="${y + 15}" x2="40" y2="${y + 15}" stroke="#333" stroke-width="2" transform="rotate(-45 34 ${y + 15})"/>
`;
  lines.forEach((t, i) => {
    s += `  <text x="52" y="${y + 19 + i * 14}" font-size="10" fill="#333">${t}</text>\n`;
  });
  return s;
}

function button(y, text, { strong = false, dashed = false, h = 40 } = {}) {
  return `  <rect x="16" y="${y}" width="328" height="${h}" rx="5" fill="#fff" stroke="#333"${strong ? ' stroke-width="2"' : ''}${dashed ? ' stroke-dasharray="4 3"' : ''}/>
  <text x="180" y="${y + h / 2 + 5}" font-size="12"${strong ? ' font-weight="bold"' : ''} text-anchor="middle" fill="#333">${text}</text>
`;
}

function bar(y, pctValue, w = 160) {
  const fill = Math.max(2, Math.round((w * Math.min(pctValue, 100)) / 100));
  return `  <rect x="28" y="${y}" width="${w}" height="6" fill="none" stroke="#777"/>
  <rect x="28" y="${y}" width="${fill}" height="6" fill="#777"/>
`;
}

function tile(y, p, { badge = true, h = 62, tag = null } = {}) {
  return `  <g>
    <rect x="16" y="${y}" width="328" height="${h}" rx="5" fill="#fff" stroke="#333"/>
    <text x="28" y="${y + 20}" font-size="12" font-weight="bold" fill="#333">${p.name}</text>
    <text x="332" y="${y + 20}" font-size="12" text-anchor="end" fill="#333">${money(p.price)}</text>
    <text x="28" y="${y + 38}" font-size="10" fill="#777">${p.qty} of ${p.cap} on shelf  ·  ${pct(p)}%</text>
${badge && low(p) ? `    <text x="332" y="${y + 38}" font-size="9" text-anchor="end" font-weight="bold" fill="#333">LOW STOCK</text>\n` : ''}${tag ? `    <text x="332" y="${y + 52}" font-size="9" text-anchor="end" fill="#777">${tag}</text>\n` : ''}${bar(y + 44, pct(p), 120)}  </g>
`;
}
const screens = {};

screens['product-list-screen'] = frame(
  appBar('Products', { right: 'Sell' }) +
  `  <rect x="16" y="88" width="328" height="30" rx="4" fill="#fff" stroke="#333"/>
  <circle cx="32" cy="103" r="5" fill="none" stroke="#777"/>
  <line x1="36" y1="107" x2="40" y2="111" stroke="#777"/>
  <text x="48" y="107" font-size="11" fill="#777">Search products</text>
` +
  label('ALL PRODUCTS (3)', 140) +
  tile(150, P1) + tile(218, P2) + tile(286, P3) +
  `  <text x="16" y="372" font-size="10" font-style="italic" fill="#777">Tap a product to open its detail screen</text>
` +
  button(390, '+  Add product', { dashed: true, h: 36 }) +
  bottomNav(0)
);

screens['product-form-screen'] = frame(
  appBar('Add product', { back: true }) +
  banner(88, ['A product named "Coca-Cola Can"', 'already exists']) +
  label('PRODUCT NAME', 168) + field(176, 'coca-cola can', { error: true }) +
  `  <text x="16" y="230" font-size="9" fill="#333">A product named "coca-cola can" already exists</text>
` +
  label('PRICE ($)', 258) + field(266, '1.50') +
  label('SHELF CAPACITY', 324) + field(332, '40', { hint: 'How many units fit on the shelf' }) +
  `  <rect x="16" y="400" width="328" height="46" rx="4" fill="none" stroke="#333" stroke-dasharray="4 3"/>
  <text x="28" y="420" font-size="10" fill="#333">Low-stock warning: 12 units or fewer</text>
  <text x="28" y="435" font-size="9" fill="#777">Calculated as 30% of shelf capacity</text>
` +
  button(466, 'Save', { strong: true }) +
  button(516, 'Cancel', { h: 36 }) +
  `  <text x="16" y="580" font-size="9" font-style="italic" fill="#777">Shown with the duplicate-name error</text>
`
);

screens['product-form-edit-screen'] = frame(
  appBar('Edit product', { back: true }) +
  `  <text x="16" y="96" font-size="9" font-style="italic" fill="#777">Name and capacity are fixed; only the price can change.</text>
` +
  label('PRODUCT NAME', 126) + field(134, 'Coca-Cola Can', { hint: 'Read-only' }) +
  label('SHELF CAPACITY', 204) + field(212, '40', { hint: 'Read-only' }) +
  banner(272, ['Product price must be greater', 'than zero']) +
  label('PRICE ($)', 340) + field(348, '0', { error: true }) +
  `  <rect x="16" y="416" width="328" height="46" rx="4" fill="none" stroke="#333" stroke-dasharray="4 3"/>
  <text x="28" y="436" font-size="10" fill="#333">Low-stock warning: 12 units or fewer</text>
  <text x="28" y="451" font-size="9" fill="#777">Unchanged by a price edit</text>
` +
  button(482, 'Save', { strong: true }) +
  button(532, 'Cancel', { h: 36 }) +
  `  <text x="16" y="596" font-size="9" font-style="italic" fill="#777">Shown with the zero-price error</text>
`
);

screens['product-detail-screen'] = frame(
  appBar(P1.name, { back: true }) +
  `  <text x="16" y="88" font-size="9" fill="#999">id a3f2c1d4-8e7b-4b1a-9c2d-65e0f1a2b3c4</text>
` +
  `  <rect x="16" y="100" width="328" height="64" rx="5" fill="#fff" stroke="#333"/>
  <text x="28" y="120" font-size="10" fill="#777">SELLING PRICE</text>
  <text x="28" y="148" font-size="22" font-weight="bold" fill="#333">${money(P1.price)}</text>
  <rect x="220" y="116" width="112" height="30" rx="4" fill="#fff" stroke="#333"/>
  <text x="276" y="135" font-size="11" text-anchor="middle" fill="#333">Change price</text>
` +
  `  <rect x="16" y="176" width="328" height="88" rx="5" fill="#fff" stroke="#333"/>
  <text x="28" y="196" font-size="10" fill="#777">ON SHELF</text>
  <text x="28" y="224" font-size="22" font-weight="bold" fill="#333">${P1.qty}</text>
  <text x="52" y="224" font-size="11" fill="#777">of ${P1.cap} shelf capacity</text>
` + bar(234, pct(P1), 150) +
  `  <text x="28" y="256" font-size="9" fill="#333">Warns at ${thr(P1)} or fewer (30%)</text>
  <text x="332" y="224" font-size="9" text-anchor="end" font-weight="bold" fill="#333">LOW STOCK</text>
  <rect x="220" y="204" width="112" height="30" rx="4" fill="#fff" stroke="#333"/>
  <text x="276" y="223" font-size="11" text-anchor="middle" fill="#333">Restock</text>
` +
  `  <text x="16" y="288" font-size="11" font-weight="bold" fill="#555">RESTOCK HISTORY (2)</text>
  <rect x="16" y="298" width="328" height="40" rx="5" fill="#fff" stroke="#333"/>
  <text x="28" y="316" font-size="11" fill="#333">16 Nov 2026</text>
  <text x="332" y="316" font-size="11" text-anchor="end" fill="#333">+10</text>
  <line x1="28" y1="326" x2="332" y2="326" stroke="#eee"/>
  <rect x="16" y="344" width="328" height="40" rx="5" fill="#fff" stroke="#333"/>
  <text x="28" y="362" font-size="11" fill="#333">18 Nov 2026</text>
  <text x="332" y="362" font-size="11" text-anchor="end" fill="#333">+8</text>
` +
  button(404, 'Edit product', { h: 36 }) +
  button(450, 'Delete product', { h: 36 }) +
  bottomNav(0)
);

screens['delete-product-dialog'] = frame(
  `  <rect x="28" y="216" width="304" height="200" rx="6" fill="#fff" stroke="#333" stroke-width="2"/>
  <text x="48" y="252" font-size="14" font-weight="bold" fill="#333">Delete product?</text>
  <line x1="28" y1="266" x2="332" y2="266" stroke="#ddd"/>
  <text x="48" y="292" font-size="11" fill="#333">${P1.name} will be removed</text>
  <text x="48" y="308" font-size="11" fill="#333">from your inventory.</text>
  <text x="48" y="330" font-size="9" font-style="italic" fill="#777">Past sales and revenue are kept.</text>
  <rect x="48" y="352" width="124" height="36" rx="4" fill="#fff" stroke="#333"/>
  <text x="110" y="375" font-size="12" text-anchor="middle" fill="#333">Cancel</text>
  <rect x="188" y="352" width="124" height="36" rx="4" fill="#fff" stroke="#333" stroke-width="2"/>
  <text x="250" y="375" font-size="12" font-weight="bold" text-anchor="middle" fill="#333">Delete</text>
  <text x="180" y="470" font-size="9" text-anchor="middle" font-style="italic" fill="#777">Modal over ProductDetailScreen</text>
`,
  { dim: true }
);
screens['restock-screen'] = frame(
  appBar('Restock', { back: true }) +
  `  <rect x="16" y="88" width="328" height="58" rx="5" fill="#fff" stroke="#333"/>
  <text x="28" y="110" font-size="12" font-weight="bold" fill="#333">${P1.name}</text>
  <text x="28" y="130" font-size="10" fill="#777">${P1.qty} of ${P1.cap} on shelf</text>
  <text x="332" y="130" font-size="9" text-anchor="end" fill="#777">warns at ${thr(P1)}</text>
` +
  label('QUANTITY RECEIVED', 172) +
  field(180, '40', { error: true }) +
  `  <text x="16" y="234" font-size="9" fill="#333">Restocking would exceed shelf capacity</text>
  <text x="16" y="247" font-size="9" fill="#333">of ${P1.cap} for "${P1.name}"</text>
` +
  label('QUICK AMOUNTS', 276) +
  `  <rect x="16" y="286" width="72" height="30" rx="4" fill="#fff" stroke="#333"/>
  <text x="52" y="305" font-size="11" text-anchor="middle" fill="#333">+12</text>
  <rect x="98" y="286" width="72" height="30" rx="4" fill="#fff" stroke="#333"/>
  <text x="134" y="305" font-size="11" text-anchor="middle" fill="#333">fill shelf</text>
  <rect x="180" y="286" width="72" height="30" rx="4" fill="#fff" stroke="#333"/>
  <text x="216" y="305" font-size="11" text-anchor="middle" fill="#333">+24</text>
` +
  label('DELIVERY DATE', 342) +
  `  <rect x="16" y="350" width="328" height="38" rx="4" fill="#fff" stroke="#333"/>
  <text x="28" y="374" font-size="12" fill="#333">30 Nov 2026</text>
  <rect x="292" y="358" width="20" height="20" fill="none" stroke="#777"/>
  <line x1="292" y1="364" x2="312" y2="364" stroke="#777"/>
` +
  `  <rect x="16" y="404" width="328" height="44" rx="4" fill="none" stroke="#333" stroke-dasharray="4 3"/>
  <text x="28" y="423" font-size="11" fill="#333">New stock: ${P1.qty} + 40 = 48  (over ${P1.cap})</text>
  <text x="28" y="438" font-size="9" fill="#333">Maximum this delivery can be: ${P1.cap - P1.qty}</text>
` +
  button(470, 'Confirm restock', { strong: true }) +
  button(520, 'Cancel', { h: 36 }) +
  `  <text x="16" y="586" font-size="9" font-style="italic" fill="#777">Shown with the over-capacity error</text>
`
);

screens['low-stock-screen'] = frame(
  appBar('Low stock', { back: true }) +
  `  <rect x="16" y="88" width="328" height="50" rx="5" fill="#fff" stroke="#333" stroke-dasharray="4 3"/>
  <text x="28" y="109" font-size="11" fill="#333">2 products are at or below their</text>
  <text x="28" y="124" font-size="11" fill="#333">low-stock warning line</text>
` +
  label('NEEDS RESTOCKING', 162) +
  `  <g>
    <rect x="16" y="172" width="328" height="76" rx="5" fill="#fff" stroke="#333"/>
    <text x="28" y="194" font-size="12" font-weight="bold" fill="#333">${P1.name}</text>
    <text x="28" y="212" font-size="10" fill="#333">${P1.qty} of ${P1.cap}  ·  ${pct(P1)}%  ·  warns at ${thr(P1)}</text>
` + bar(220, pct(P1), 160) +
  `    <rect x="248" y="196" width="84" height="26" rx="4" fill="#fff" stroke="#333"/>
    <text x="290" y="213" font-size="10" text-anchor="middle" fill="#333">Restock</text>
  </g>
  <g>
    <rect x="16" y="256" width="328" height="76" rx="5" fill="#fff" stroke="#333"/>
    <text x="28" y="278" font-size="12" font-weight="bold" fill="#333">${P2.name}</text>
    <text x="28" y="296" font-size="10" fill="#333">${P2.qty} of ${P2.cap}  ·  ${pct(P2)}%  ·  warns at ${thr(P2)}</text>
` + bar(304, pct(P2), 160) +
  `    <rect x="248" y="280" width="84" height="26" rx="4" fill="#fff" stroke="#333"/>
    <text x="290" y="297" font-size="10" text-anchor="middle" fill="#333">Restock</text>
  </g>
` +
  `  <text x="16" y="368" font-size="10" font-style="italic" fill="#777">List built from InventoryService.lowStockProducts()</text>
  <text x="16" y="386" font-size="10" font-style="italic" fill="#777">Tap a row to open ProductDetailScreen</text>
` +
  bottomNav(2)
);

screens['sell-screen'] = frame(
  appBar('Record sale', { back: true }) +
  label('PRODUCT', 102) +
  `  <rect x="16" y="110" width="328" height="44" rx="4" fill="#fff" stroke="#333"/>
  <text x="28" y="137" font-size="12" fill="#333">${P1.name}</text>
  <text x="332" y="137" font-size="12" text-anchor="end" fill="#777">v</text>
  <text x="16" y="170" font-size="9" fill="#777">On shelf: ${P1.qty}  ·  ${money(P1.price)} each</text>
` +
  label('QUANTITY', 202) +
  field(210, '99', { error: true }) +
  `  <text x="16" y="266" font-size="9" fill="#333">Not enough stock for "${P1.name}":</text>
  <text x="16" y="279" font-size="9" fill="#333">99 requested, ${P1.qty} on hand</text>
  <rect x="16" y="292" width="40" height="32" rx="4" fill="#fff" stroke="#333"/>
  <text x="36" y="312" font-size="15" text-anchor="middle" fill="#333">-</text>
  <rect x="66" y="292" width="40" height="32" rx="4" fill="#fff" stroke="#333"/>
  <text x="86" y="312" font-size="15" text-anchor="middle" fill="#333">+</text>
` +
  label('SALE DATE', 352) +
  `  <rect x="16" y="360" width="328" height="38" rx="4" fill="#fff" stroke="#333"/>
  <text x="28" y="384" font-size="12" fill="#333">16 Nov 2026</text>
  <rect x="292" y="368" width="20" height="20" fill="none" stroke="#777"/>
  <line x1="292" y1="374" x2="312" y2="374" stroke="#777"/>
  <rect x="16" y="416" width="328" height="54" rx="5" fill="#fff" stroke="#333"/>
  <text x="28" y="438" font-size="10" fill="#777">TOTAL</text>
  <text x="28" y="460" font-size="18" font-weight="bold" fill="#333">${money(99 * P1.price)}</text>
  <text x="332" y="460" font-size="10" text-anchor="end" fill="#777">99 x ${money(P1.price)}</text>
` +
  button(492, 'Confirm sale', { strong: true }) +
  button(542, 'Cancel', { h: 36 }) +
  `  <text x="16" y="600" font-size="9" font-style="italic" fill="#777">Shown with the oversell error</text>
`
);

screens['daily-sales-screen'] = frame(
  appBar('Daily revenue') +
  `  <rect x="16" y="88" width="328" height="40" rx="4" fill="#fff" stroke="#333"/>
  <line x1="40" y1="108" x2="52" y2="98" stroke="#333" stroke-width="2"/>
  <line x1="40" y1="108" x2="28" y2="98" stroke="#333" stroke-width="2"/>
  <text x="180" y="113" font-size="12" text-anchor="middle" fill="#333">16 Nov 2026</text>
  <line x1="308" y1="108" x2="320" y2="98" stroke="#333" stroke-width="2"/>
  <line x1="308" y1="108" x2="332" y2="98" stroke="#333" stroke-width="2"/>
  <rect x="16" y="142" width="328" height="86" rx="5" fill="#fff" stroke="#333" stroke-width="2"/>
  <text x="28" y="166" font-size="10" fill="#777">TOTAL REVENUE</text>
  <text x="28" y="200" font-size="28" font-weight="bold" fill="#333">$5.00</text>
  <text x="332" y="200" font-size="10" text-anchor="end" fill="#777">2 sales</text>
  <rect x="16" y="240" width="100" height="52" rx="4" fill="#fff" stroke="#333"/>
  <text x="66" y="260" font-size="9" text-anchor="middle" fill="#777">ITEMS SOLD</text>
  <text x="66" y="280" font-size="14" font-weight="bold" text-anchor="middle" fill="#333">3</text>
  <rect x="128" y="240" width="100" height="52" rx="4" fill="#fff" stroke="#333"/>
  <text x="178" y="260" font-size="9" text-anchor="middle" fill="#777">PRODUCTS</text>
  <text x="178" y="280" font-size="14" font-weight="bold" text-anchor="middle" fill="#333">2</text>
  <rect x="240" y="240" width="104" height="52" rx="4" fill="#fff" stroke="#333"/>
  <text x="292" y="260" font-size="9" text-anchor="middle" fill="#777">AVG. SALE</text>
  <text x="292" y="280" font-size="14" font-weight="bold" text-anchor="middle" fill="#333">$2.50</text>
` +
  label('SALES TODAY', 326) +
  `  <rect x="16" y="336" width="328" height="54" rx="5" fill="#fff" stroke="#333"/>
  <text x="28" y="357" font-size="12" font-weight="bold" fill="#333">${P1.name}</text>
  <text x="332" y="357" font-size="12" text-anchor="end" fill="#333">$3.00</text>
  <text x="28" y="375" font-size="10" fill="#777">2 x ${money(P1.price)}  ·  09:15</text>
  <rect x="16" y="400" width="328" height="54" rx="5" fill="#fff" stroke="#333"/>
  <text x="28" y="421" font-size="12" font-weight="bold" fill="#333">${P2.name}</text>
  <text x="332" y="421" font-size="12" text-anchor="end" fill="#333">$2.00</text>
  <text x="28" y="439" font-size="10" fill="#777">1 x ${money(P2.price)}  ·  11:40</text>
` +
  `  <text x="16" y="478" font-size="10" font-style="italic" fill="#777">Total from SalesService.dayTotalInCents(day)</text>
` +
  bottomNav(1)
);

if (require.main === module) {
  for (const [name, svg] of Object.entries(screens)) {
    fs.writeFileSync(path.join(ROOT, 'wireframes', name + '.svg'), svg);
    console.log('wrote wireframes/' + name + '.svg');
  }
}
module.exports = { screens, W, H };


