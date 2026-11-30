import fs from 'fs';

// Minimal valid JPEG (1x1 pixel)
const jpegHeader = Buffer.from('FFD8FFE000104A46494600010100000100010000', 'hex');

const photos = [
  'hero-travel', 'service-leisure', 'service-corporate', 'service-honeymoon', 'service-groups',
  'trip-italy', 'trip-maldives', 'trip-patagonia', 'trip-japan',
  'step-briefing', 'step-itinerary', 'step-booking', 'step-support',
  'team-luciana', 'team-rafael', 'team-mariana', 'team-carlos', 'client-couple'
];

photos.forEach(p => {
  fs.writeFileSync(`assets/photos/${p}.jpg`, jpegHeader);
});

console.log('Created placeholder JPEGs');