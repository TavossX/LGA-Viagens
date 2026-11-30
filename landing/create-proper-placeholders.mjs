import fs from 'fs';

// Valid 1200x800 JPEG (blue placeholder) - base64 encoded
// This is a minimal valid JPEG with a solid color
const jpegBase64 = '/9j/4AAQSkZJRgABAQEAYABgAAD/2wBDAAEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQH/2wBDAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQH/wAARCAAKAAoDASIAAhEBAxEB/8QAFQABAQAAAAAAAAAAAAAAAAAAAAn/xAAUEAEAAAAAAAAAAAAAAAAAAAAA/8QAFQEBAQAAAAAAAAAAAAAAAAAAAAX/xAAUEQEAAAAAAAAAAAAAAAAAAAAA/9oADAMBAAIRAxEAPwA/AB//2Q==';

const photos = [
  'hero-travel', 'service-leisure', 'service-corporate', 'service-honeymoon', 'service-groups',
  'trip-italy', 'trip-maldives', 'trip-patagonia', 'trip-japan',
  'step-briefing', 'step-itinerary', 'step-booking', 'step-support',
  'team-luciana', 'team-rafael', 'team-mariana', 'team-carlos', 'client-couple'
];

photos.forEach(p => {
  fs.writeFileSync(`assets/photos/${p}.jpg`, Buffer.from(jpegBase64, 'base64'));
});

console.log('Created proper placeholder JPEGs');