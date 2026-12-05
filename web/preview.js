'use strict';
const sharp = require('sharp');

async function generatePreview() {
  // Browser theme depends on the viewer, so its static preview uses light mode.
  const theme = process.env.APP_THEME;
  const dark = theme === 'dark' || theme === 'custom-dark';
  const background = theme === 'custom-dark' ? process.env.COLOR_DARK
    : theme === 'custom-light' ? process.env.COLOR_LIGHT : dark ? '#000000' : '#ffffff';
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
