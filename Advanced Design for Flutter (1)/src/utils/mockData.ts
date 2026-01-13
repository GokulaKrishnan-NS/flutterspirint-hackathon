import { Task, DayLoad, LoadLevel, Achievement, CareerStep } from '../types';

export const generateMockTasks = (): Task[] => {
  const today = new Date();
  
  return [
    {
      id: '1',
      title: 'Data Structures Assignment',
      subject: 'Computer Science',
      deadline: new Date(today.getTime() + 2 * 24 * 60 * 60 * 1000),
      effort: 'heavy',
      status: 'in_progress',
      createdAt: new Date(today.getTime() - 3 * 24 * 60 * 60 * 1000),
    },
    {
      id: '2',
      title: 'Network Security Lab',
      subject: 'Cybersecurity',
      deadline: new Date(today.getTime() + 1 * 24 * 60 * 60 * 1000),
      effort: 'heavy',
      status: 'not_started',
      createdAt: new Date(today.getTime() - 2 * 24 * 60 * 60 * 1000),
    },
    {
      id: '3',
      title: 'Read Chapter 5',
      subject: 'Operating Systems',
      deadline: new Date(today.getTime() + 3 * 24 * 60 * 60 * 1000),
      effort: 'light',
      status: 'completed',
      createdAt: new Date(today.getTime() - 5 * 24 * 60 * 60 * 1000),
    },
    {
      id: '4',
      title: 'Complete Web App Project',
      subject: 'Web Development',
      deadline: new Date(today.getTime() + 5 * 24 * 60 * 60 * 1000),
      effort: 'heavy',
      status: 'in_progress',
      createdAt: new Date(today.getTime() - 7 * 24 * 60 * 60 * 1000),
    },
    {
      id: '5',
      title: 'Python Practice Problems',
      subject: 'Programming',
      deadline: new Date(today.getTime() + 4 * 24 * 60 * 60 * 1000),
      effort: 'medium',
      status: 'not_started',
      createdAt: new Date(today.getTime() - 1 * 24 * 60 * 60 * 1000),
    },
    {
      id: '6',
      title: 'Database Design Report',
      subject: 'Database Systems',
      deadline: new Date(today.getTime() + 6 * 24 * 60 * 60 * 1000),
      effort: 'medium',
      status: 'not_started',
      createdAt: new Date(today.getTime() - 4 * 24 * 60 * 60 * 1000),
    },
  ];
};

export const calculateDayLoad = (tasks: Task[], date: Date): DayLoad => {
  const dayTasks = tasks.filter(task => {
    const taskDate = new Date(task.deadline);
    return taskDate.toDateString() === date.toDateString();
  });
  
  const heavyCount = dayTasks.filter(t => t.effort === 'heavy').length;
  const mediumCount = dayTasks.filter(t => t.effort === 'medium').length;
  
  let loadLevel: LoadLevel = 'safe';
  
  if (heavyCount >= 2 || (heavyCount === 1 && mediumCount >= 2)) {
    loadLevel = 'overload';
  } else if (heavyCount === 1 || mediumCount >= 2) {
    loadLevel = 'heavy';
  }
  
  return {
    date,
    loadLevel,
    taskCount: dayTasks.length,
    tasks: dayTasks,
  };
};

export const generateMonthData = (tasks: Task[], year: number, month: number): DayLoad[] => {
  const daysInMonth = new Date(year, month + 1, 0).getDate();
  const monthData: DayLoad[] = [];
  
  for (let day = 1; day <= daysInMonth; day++) {
    const date = new Date(year, month, day);
    monthData.push(calculateDayLoad(tasks, date));
  }
  
  return monthData;
};

export const mockAchievements: Achievement[] = [
  {
    id: '1',
    title: 'First Step',
    description: 'Completed your first task',
    icon: '🎯',
    unlockedAt: new Date(),
  },
  {
    id: '2',
    title: '5-Day Streak',
    description: 'Maintained a 5-day streak',
    icon: '🔥',
    unlockedAt: new Date(),
  },
  {
    id: '3',
    title: 'Week Warrior',
    description: 'Completed all tasks in a week',
    icon: '⚔️',
  },
  {
    id: '4',
    title: 'Heavy Lifter',
    description: 'Completed 10 heavy tasks',
    icon: '💪',
  },
  {
    id: '5',
    title: 'Early Bird',
    description: 'Completed a task before deadline',
    icon: '🦅',
    unlockedAt: new Date(),
  },
];

export const careerRoadmap: Record<string, CareerStep[]> = {
  'Penetration Tester': [
    {
      id: '1',
      level: 'beginner',
      title: 'Fundamentals',
      description: 'Learn networking and Linux basics',
      estimatedTime: '3 months',
      completed: true,
      checklist: [
        { id: '1-1', task: 'Complete Linux command line basics', completed: true },
        { id: '1-2', task: 'Understand TCP/IP networking', completed: true },
        { id: '1-3', task: 'Learn basic scripting (Bash/Python)', completed: false },
      ],
    },
    {
      id: '2',
      level: 'intermediate',
      title: 'Security Concepts',
      description: 'Master ethical hacking techniques',
      estimatedTime: '6 months',
      completed: false,
      checklist: [
        { id: '2-1', task: 'Study OWASP Top 10', completed: false },
        { id: '2-2', task: 'Practice on HackTheBox', completed: false },
        { id: '2-3', task: 'Learn web application security', completed: false },
      ],
    },
    {
      id: '3',
      level: 'advanced',
      title: 'Certification & Practice',
      description: 'Get certified and build portfolio',
      estimatedTime: '12 months',
      completed: false,
      checklist: [
        { id: '3-1', task: 'Complete CEH or OSCP certification', completed: false },
        { id: '3-2', task: 'Participate in bug bounty programs', completed: false },
        { id: '3-3', task: 'Build professional portfolio', completed: false },
      ],
    },
  ],
  'Software Developer': [
    {
      id: '1',
      level: 'beginner',
      title: 'Programming Basics',
      description: 'Master a programming language',
      estimatedTime: '4 months',
      completed: false,
      checklist: [
        { id: '1-1', task: 'Learn JavaScript/Python fundamentals', completed: false },
        { id: '1-2', task: 'Understand data structures', completed: false },
        { id: '1-3', task: 'Practice algorithm problems', completed: false },
      ],
    },
    {
      id: '2',
      level: 'intermediate',
      title: 'Full Stack Development',
      description: 'Build complete applications',
      estimatedTime: '6 months',
      completed: false,
      checklist: [
        { id: '2-1', task: 'Learn React/Angular/Vue', completed: false },
        { id: '2-2', task: 'Master Node.js/Django backend', completed: false },
        { id: '2-3', task: 'Work with databases (SQL/NoSQL)', completed: false },
      ],
    },
    {
      id: '3',
      level: 'advanced',
      title: 'Production & Portfolio',
      description: 'Deploy real-world projects',
      estimatedTime: '8 months',
      completed: false,
      checklist: [
        { id: '3-1', task: 'Build 3+ portfolio projects', completed: false },
        { id: '3-2', task: 'Learn CI/CD and DevOps basics', completed: false },
        { id: '3-3', task: 'Contribute to open source', completed: false },
      ],
    },
  ],
};
