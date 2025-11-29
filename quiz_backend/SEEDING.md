# Database Seeding

This script populates the database with sample data for testing.

## Usage

```bash
cd /workspace/quiz_backend
npm run seed
```

## What it creates

### 1 App
- Quiz Master (General Knowledge app)
- App ID: `00000000-0000-0000-0000-000000000001`

### 5 Categories
- General Knowledge
- Science
- History
- Geography
- Mathematics

### 13 Sample Questions
- Mix of multiple choice and true/false questions
- Different difficulty levels (easy, medium, hard)
- Different point values
- Explanations for each answer

## Running Multiple Times

The script is idempotent - it will:
- ✅ Skip existing questions
- ✅ Create only new data
- ✅ Show summary of what was created/skipped

## Customizing

Edit `/workspace/quiz_backend/src/utils/seed.js` to add more:
- Questions
- Categories
- Apps
- Different difficulty levels

## Example Output

```
🌱 Starting database seeding...

📱 Creating/updating app...
✅ App created

📂 Creating categories...
  ✅ General Knowledge
  ✅ Science
  ✅ History
  ✅ Geography
  ✅ Mathematics

❓ Creating questions...
  ✅ Created 13 new questions

📊 Database Summary:
  📂 Categories: 5
  ❓ Questions: 13

✅ Database seeding completed successfully!
```
