import sequelize from '../config/database.js';
import { App, Category, Question } from '../models/index.js';

// Sample data
const sampleApp = {
  app_id: '00000000-0000-0000-0000-000000000001',
  app_name: 'Quiz Master',
  package_name: 'com.quizmaster.general',
  domain: 'quizmaster.local',
  status: 'active',
  theme_config: {
    primary_color: '#2196F3',
    secondary_color: '#FF9800',
    logo_url: null
  }
};

const sampleCategories = [
  { name: 'General Knowledge', description: 'Test your general knowledge', sort_order: 1 },
  { name: 'Science', description: 'Scientific questions', sort_order: 2 },
  { name: 'History', description: 'Historical events and facts', sort_order: 3 },
  { name: 'Geography', description: 'World geography', sort_order: 4 },
  { name: 'Mathematics', description: 'Math problems', sort_order: 5 },
];

const sampleQuestions = [
  // General Knowledge
  {
    category_name: 'General Knowledge',
    question_type: 'multiple_choice',
    question_text: 'What is the capital of France?',
    options: ['London', 'Berlin', 'Paris', 'Madrid'],
    correct_answer: 'Paris',
    explanation: 'Paris has been the capital of France since the 12th century.',
    difficulty: 'easy',
    points: 10,
    time_limit: 30
  },
  {
    category_name: 'General Knowledge',
    question_type: 'multiple_choice',
    question_text: 'Which planet is known as the Red Planet?',
    options: ['Venus', 'Mars', 'Jupiter', 'Saturn'],
    correct_answer: 'Mars',
    explanation: 'Mars appears red due to iron oxide (rust) on its surface.',
    difficulty: 'easy',
    points: 10,
    time_limit: 30
  },
  {
    category_name: 'General Knowledge',
    question_type: 'true_false',
    question_text: 'The Great Wall of China is visible from space.',
    options: ['True', 'False'],
    correct_answer: 'False',
    explanation: 'This is a common myth. The Great Wall is not visible from space with the naked eye.',
    difficulty: 'medium',
    points: 15,
    time_limit: 20
  },
  
  // Science
  {
    category_name: 'Science',
    question_type: 'multiple_choice',
    question_text: 'What is the chemical symbol for water?',
    options: ['H2O', 'CO2', 'O2', 'N2'],
    correct_answer: 'H2O',
    explanation: 'Water is composed of two hydrogen atoms and one oxygen atom.',
    difficulty: 'easy',
    points: 10,
    time_limit: 30
  },
  {
    category_name: 'Science',
    question_type: 'multiple_choice',
    question_text: 'What is the speed of light in vacuum?',
    options: ['300,000 km/s', '150,000 km/s', '450,000 km/s', '100,000 km/s'],
    correct_answer: '300,000 km/s',
    explanation: 'Light travels at approximately 299,792,458 meters per second in vacuum.',
    difficulty: 'medium',
    points: 15,
    time_limit: 30
  },
  {
    category_name: 'Science',
    question_type: 'true_false',
    question_text: 'The Sun is a star.',
    options: ['True', 'False'],
    correct_answer: 'True',
    explanation: 'The Sun is a medium-sized star at the center of our solar system.',
    difficulty: 'easy',
    points: 10,
    time_limit: 20
  },
  
  // History
  {
    category_name: 'History',
    question_type: 'multiple_choice',
    question_text: 'In which year did World War II end?',
    options: ['1943', '1944', '1945', '1946'],
    correct_answer: '1945',
    explanation: 'World War II ended in 1945 with Germany surrendering in May and Japan in September.',
    difficulty: 'medium',
    points: 15,
    time_limit: 30
  },
  {
    category_name: 'History',
    question_type: 'multiple_choice',
    question_text: 'Who was the first President of the United States?',
    options: ['Thomas Jefferson', 'George Washington', 'Abraham Lincoln', 'John Adams'],
    correct_answer: 'George Washington',
    explanation: 'George Washington served as the first President from 1789 to 1797.',
    difficulty: 'easy',
    points: 10,
    time_limit: 30
  },
  
  // Geography
  {
    category_name: 'Geography',
    question_type: 'multiple_choice',
    question_text: 'What is the largest ocean on Earth?',
    options: ['Atlantic Ocean', 'Indian Ocean', 'Pacific Ocean', 'Arctic Ocean'],
    correct_answer: 'Pacific Ocean',
    explanation: 'The Pacific Ocean covers about 46% of Earth\'s water surface.',
    difficulty: 'easy',
    points: 10,
    time_limit: 30
  },
  {
    category_name: 'Geography',
    question_type: 'multiple_choice',
    question_text: 'Which country has the most time zones?',
    options: ['USA', 'Russia', 'France', 'China'],
    correct_answer: 'France',
    explanation: 'France has 12 time zones due to its overseas territories.',
    difficulty: 'hard',
    points: 20,
    time_limit: 30
  },
  
  // Mathematics
  {
    category_name: 'Mathematics',
    question_type: 'multiple_choice',
    question_text: 'What is 12 × 12?',
    options: ['124', '144', '134', '154'],
    correct_answer: '144',
    explanation: '12 multiplied by 12 equals 144.',
    difficulty: 'easy',
    points: 10,
    time_limit: 20
  },
  {
    category_name: 'Mathematics',
    question_type: 'multiple_choice',
    question_text: 'What is the value of π (pi) approximately?',
    options: ['2.14', '3.14', '4.14', '5.14'],
    correct_answer: '3.14',
    explanation: 'Pi is approximately 3.14159265359...',
    difficulty: 'easy',
    points: 10,
    time_limit: 30
  },
  {
    category_name: 'Mathematics',
    question_type: 'true_false',
    question_text: 'Zero is a positive number.',
    options: ['True', 'False'],
    correct_answer: 'False',
    explanation: 'Zero is neither positive nor negative.',
    difficulty: 'easy',
    points: 10,
    time_limit: 20
  }
];

async function seedDatabase() {
  try {
    console.log('🌱 Starting database seeding...\n');

    // Create or update app
    console.log('📱 Creating/updating app...');
    const [app, appCreated] = await App.findOrCreate({
      where: { app_id: sampleApp.app_id },
      defaults: sampleApp
    });
    console.log(appCreated ? '✅ App created' : '✅ App already exists');

    // Create categories
    console.log('\n📂 Creating categories...');
    const createdCategories = {};
    for (const cat of sampleCategories) {
      const [category, created] = await Category.findOrCreate({
        where: { 
          app_id: app.app_id,
          name: cat.name 
        },
        defaults: {
          app_id: app.app_id,
          ...cat,
          is_active: true
        }
      });
      createdCategories[cat.name] = category;
      console.log(`  ${created ? '✅' : '⏭️'}  ${cat.name}`);
    }

    // Create questions
    console.log('\n❓ Creating questions...');
    let questionsCreated = 0;
    let questionsSkipped = 0;

    for (const q of sampleQuestions) {
      const category = createdCategories[q.category_name];
      
      if (!category) {
        console.log(`  ⚠️  Category not found: ${q.category_name}`);
        continue;
      }

      // Check if question already exists
      const existingQuestion = await Question.findOne({
        where: {
          question_text: q.question_text,
          category_id: category.category_id
        }
      });

      if (existingQuestion) {
        questionsSkipped++;
        continue;
      }

      await Question.create({
        app_id: app.app_id,
        category_id: category.category_id,
        question_type: q.question_type,
        question_text: q.question_text,
        options: q.options,
        correct_answer: q.correct_answer,
        explanation: q.explanation,
        difficulty: q.difficulty,
        points: q.points,
        time_limit: q.time_limit,
        is_active: true
      });

      questionsCreated++;
    }

    console.log(`  ✅ Created ${questionsCreated} new questions`);
    if (questionsSkipped > 0) {
      console.log(`  ⏭️  Skipped ${questionsSkipped} existing questions`);
    }

    // Print summary
    console.log('\n📊 Database Summary:');
    const totalCategories = await Category.count({ where: { app_id: app.app_id } });
    const totalQuestions = await Question.count({ where: { app_id: app.app_id } });
    console.log(`  📂 Categories: ${totalCategories}`);
    console.log(`  ❓ Questions: ${totalQuestions}`);

    console.log('\n✅ Database seeding completed successfully!\n');
    process.exit(0);
  } catch (error) {
    console.error('❌ Error seeding database:', error);
    process.exit(1);
  }
}

// Run seeding
seedDatabase();
