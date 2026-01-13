import { CheckCircle2, Circle, Target, TrendingUp } from 'lucide-react';
import { UserProfile } from '../App';

interface CareerProps {
  userProfile: UserProfile | null;
}

const careerRoadmaps: Record<string, {
  beginner: string[];
  intermediate: string[];
  advanced: string[];
}> = {
  'Software Developer': {
    beginner: [
      'Learn programming fundamentals',
      'Master one programming language',
      'Build 3-5 small projects',
      'Understand version control (Git)',
    ],
    intermediate: [
      'Learn data structures & algorithms',
      'Build full-stack applications',
      'Contribute to open source',
      'Learn testing & debugging',
    ],
    advanced: [
      'Master system design',
      'Lead technical projects',
      'Mentor junior developers',
      'Contribute to architecture decisions',
    ],
  },
  'Penetration Tester': {
    beginner: [
      'Learn networking fundamentals',
      'Understand Linux/Unix systems',
      'Study basic security concepts',
      'Practice with CTF challenges',
    ],
    intermediate: [
      'Master common vulnerabilities (OWASP)',
      'Learn penetration testing tools',
      'Get certified (CEH, OSCP)',
      'Build a home lab',
    ],
    advanced: [
      'Specialize in advanced exploits',
      'Conduct professional engagements',
      'Develop custom security tools',
      'Contribute to security research',
    ],
  },
  'Data Analyst': {
    beginner: [
      'Learn Excel & spreadsheets',
      'Understand statistics basics',
      'Learn SQL fundamentals',
      'Create basic visualizations',
    ],
    intermediate: [
      'Master data visualization tools',
      'Learn Python/R for analysis',
      'Work with real datasets',
      'Build analytical dashboards',
    ],
    advanced: [
      'Apply machine learning basics',
      'Lead data-driven projects',
      'Communicate insights effectively',
      'Mentor junior analysts',
    ],
  },
  'Full Stack Developer': {
    beginner: [
      'Learn HTML, CSS, JavaScript',
      'Build responsive websites',
      'Understand backend basics',
      'Learn REST API concepts',
    ],
    intermediate: [
      'Master frontend framework (React/Vue)',
      'Learn backend framework (Node/Django)',
      'Work with databases',
      'Deploy applications',
    ],
    advanced: [
      'Master cloud platforms (AWS/Azure)',
      'Implement CI/CD pipelines',
      'Optimize application performance',
      'Lead full-stack projects',
    ],
  },
  'Default': {
    beginner: [
      'Build strong fundamentals',
      'Complete coursework excellently',
      'Work on practical projects',
      'Network with professionals',
    ],
    intermediate: [
      'Gain real-world experience',
      'Build portfolio projects',
      'Contribute to communities',
      'Develop soft skills',
    ],
    advanced: [
      'Take on leadership roles',
      'Mentor others',
      'Stay updated with trends',
      'Build professional network',
    ],
  },
};

const dailyTips = [
  'What did you learn today that you can apply tomorrow?',
  'Which skill are you actively improving this week?',
  'Have you helped someone learn something new recently?',
  'What problem-solving approach worked well for you today?',
  'How can you make your current project more efficient?',
  'What industry trend are you exploring this month?',
];

export function Career({ userProfile }: CareerProps) {
  if (!userProfile) return null;

  const roadmap = careerRoadmaps[userProfile.careerGoal] || careerRoadmaps['Default'];
  const todayTip = dailyTips[new Date().getDate() % dailyTips.length];

  return (
    <div className="p-4 pt-6">
      <div className="mb-6">
        <h1 className="text-3xl mb-1 text-slate-800">
          Career Focus
        </h1>
        <p className="text-slate-500">
          Connect daily effort to long-term goals
        </p>
      </div>

      {/* Career Goal Header */}
      <div className="bg-gradient-to-r from-indigo-500 to-blue-500 rounded-2xl shadow-lg p-6 mb-4 text-white">
        <div className="flex items-center gap-3 mb-2">
          <Target className="w-6 h-6" />
          <h2 className="text-xl">Your Goal</h2>
        </div>
        <div className="text-2xl mb-1">{userProfile.careerGoal}</div>
        <div className="text-indigo-100 text-sm">{userProfile.stream}</div>
      </div>

      {/* Daily Reflection */}
      <div className="bg-amber-50 rounded-2xl p-6 mb-4 border border-amber-200">
        <div className="flex items-start gap-3">
          <TrendingUp className="w-5 h-5 text-amber-600 flex-shrink-0 mt-0.5" />
          <div>
            <h3 className="text-amber-900 mb-1">Daily Reflection</h3>
            <p className="text-amber-700 text-sm">{todayTip}</p>
          </div>
        </div>
      </div>

      {/* Roadmap */}
      <div className="space-y-4">
        {/* Beginner */}
        <div className="bg-white rounded-2xl shadow-lg p-6">
          <div className="flex items-center gap-2 mb-4">
            <div className="w-3 h-3 bg-green-500 rounded-full" />
            <h3 className="text-lg text-slate-800">Beginner</h3>
          </div>
          <div className="space-y-2">
            {roadmap.beginner.map((step, index) => (
              <div key={index} className="flex items-start gap-3 p-3 bg-slate-50 rounded-lg">
                <Circle className="w-5 h-5 text-slate-400 flex-shrink-0 mt-0.5" />
                <span className="text-slate-700 text-sm">{step}</span>
              </div>
            ))}
          </div>
        </div>

        {/* Intermediate */}
        <div className="bg-white rounded-2xl shadow-lg p-6">
          <div className="flex items-center gap-2 mb-4">
            <div className="w-3 h-3 bg-yellow-500 rounded-full" />
            <h3 className="text-lg text-slate-800">Intermediate</h3>
          </div>
          <div className="space-y-2">
            {roadmap.intermediate.map((step, index) => (
              <div key={index} className="flex items-start gap-3 p-3 bg-slate-50 rounded-lg">
                <Circle className="w-5 h-5 text-slate-400 flex-shrink-0 mt-0.5" />
                <span className="text-slate-700 text-sm">{step}</span>
              </div>
            ))}
          </div>
        </div>

        {/* Advanced */}
        <div className="bg-white rounded-2xl shadow-lg p-6">
          <div className="flex items-center gap-2 mb-4">
            <div className="w-3 h-3 bg-indigo-500 rounded-full" />
            <h3 className="text-lg text-slate-800">Advanced</h3>
          </div>
          <div className="space-y-2">
            {roadmap.advanced.map((step, index) => (
              <div key={index} className="flex items-start gap-3 p-3 bg-slate-50 rounded-lg">
                <Circle className="w-5 h-5 text-slate-400 flex-shrink-0 mt-0.5" />
                <span className="text-slate-700 text-sm">{step}</span>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Motivation */}
      <div className="mt-4 bg-gradient-to-r from-purple-50 to-pink-50 rounded-2xl p-6 border border-purple-200">
        <p className="text-slate-700 text-center">
          "Every task you complete is a step toward {userProfile.careerGoal}"
        </p>
      </div>
    </div>
  );
}
