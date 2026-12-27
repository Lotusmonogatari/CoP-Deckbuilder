// Draws design/home_skylines/*.svg into assets/backgrounds/ (2026-12-27): Sapporo in each city's own style, behind Step out while a city's look
// is worn at home. Run after changing a drawing: node tools/render_home_skylines.js. A painted file of the same name can replace any of them.
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');
const from = path.join(__dirname, '../design/home_skylines'), to = path.join(__dirname, '../assets/backgrounds');
(async () => {
	const browser = await chromium.launch();
	for (const file of fs.readdirSync(from).filter(name => name.endsWith('.svg'))) {
		const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1080 / 390 });
		await page.setContent('<body style="margin:0">' + fs.readFileSync(path.join(from, file), 'utf8') + '</body>');
		await page.screenshot({ path: path.join(to, file.replace('.svg', '.png')) });
		await page.close();
	}
	await browser.close();
})();
