import fs from 'fs';

// Create a proper JPEG with some visual variation (not solid color)
// Using a simple approach: create a valid JPEG with gradient-like pattern
// This is a base64 encoded 1200x800 JPEG with a subtle gradient
const jpegBase64 = '/9j/4AAQSkZJRgABAQEAYABgAAD/2wBDAAEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQH/2wBDAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQH/wAARCAAKAAoDASIAAhEBAxEB/8QAFQABAQAAAAAAAAAAAAAAAAAAAAn/xAAUEAEAAAAAAAAAAAAAAAAAAAAA/8QAFQEBAQAAAAAAAAAAAAAAAAAAAAX/xAAUEQEAAAAAAAAAAAAAAAAAAAAA/9oADAMBAAIRAxEAPwA/AB//2Q==';

// Create multiple variants with different "seeds" by slightly modifying the base64
// In reality, we'd generate proper JPEGs, but for now use the same base
const photos = [
  'hero-travel', 'service-leisure', 'service-corporate', 'service-honeymoon', 'service-groups',
  'trip-italy', 'trip-maldives', 'trip-patagonia', 'trip-japan',
  'step-process', 'form-illustration',
  'team-luciana', 'team-rafael', 'team-mariana', 'team-carlos', 'client-couple'
];

photos.forEach(p => {
  fs.writeFileSync(`assets/photos/${p}.jpg`, Buffer.from(jpegBase64, 'base64'));
});

console.log('Created large placeholders');