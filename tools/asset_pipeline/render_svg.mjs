import fs from 'node:fs';
import { Resvg } from '@resvg/resvg-js';

// Render một file SVG sang PNG ở chiều rộng yêu cầu bằng Rust Resvg.
const [, , inputSvg, outputPng, widthArg] = process.argv;
if (!inputSvg || !outputPng) {
  console.error('Usage: node render_svg.mjs <input.svg> <output.png> [width]');
  process.exit(2);
}

const width = Number.parseInt(widthArg || '192', 10);
const svgData = fs.readFileSync(inputSvg, 'utf8');
const resvg = new Resvg(svgData, {
  fitTo: { mode: 'width', value: width },
  background: 'rgba(0,0,0,0)',
});
const pngData = resvg.render().asPng();
fs.writeFileSync(outputPng, pngData);
