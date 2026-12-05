'use strict';
const sharp = require('sharp');

async function generatePreview() {
  // Browser theme depends on the viewer, so its static preview uses light mode.
  const dark = process.env.APP_THEME === 'dark';
  const background = dark ? process.env.COLOR_DARK : process.env.COLOR_LIGHT;
  let logo = sharp('/app/logo.png').resize(512, 512, { fit: 'inside' }).ensureAlpha();
  if (!dark && process.env.LOGO_MODE === 'reactive') {
    logo = logo.recomb([[0, 0, 0], [0, 0, 0], [0, 0, 0]]);
  }
  const overlay = await logo.png().toBuffer();
  await sharp({ create: { width: 512, height: 512, channels: 3, background } })
    .composite([{ input: overlay, gravity: 'centre' }])
    .jpeg({ quality: 90 })
    .toFile('/tmp/www/logo.jpg');
}

generatePreview().catch(error => {
  console.error('Unable to generate logo preview:', error.message);
  process.exit(1);
});
