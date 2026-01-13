export type LoadLevel = 'safe' | 'heavy' | 'overload';
export type TaskStatus = 'not_started' | 'in_progress' | 'completed';
export type EffortLevel = 'light' | 'medium' | 'heavy';
export type Stream = 'CSE' | 'IT' | 'ECE' | 'MECH' | 'CIVIL' | 'OTHER';
export type CareerGoal = 
  | 'Penetration Tester' 
  | 'Software Developer' 
  | 'Data Scientist' 
  | 'Cloud Architect' 
  | 'DevOps Engineer'
  | 'ML Engineer';

export interface Task {
  id: string;
  title: string;
  subject: string;
  deadline: Date;
  effort: EffortLevel;
  status: TaskStatus;
  createdAt: Date;
}

export interface DayLoad {
  date: Date;
  loadLevel: LoadLevel;
  taskCount: number;
  tasks: Task[];
}

export interface WeeklyStats {
  loadLevel: LoadLevel;
  comparison: 'lighter' | 'heavier' | 'same';
  heavyTaskCount: number;
  totalTaskCount: number;
  completionRate: number;
}

export interface Achievement {
  id: string;
  title: string;
  description: string;
  icon: string;
  unlockedAt?: Date;
}

export interface UserProfile {
  name?: string;
  stream?: Stream;
  careerGoal?: CareerGoal;
  streak: number;
  points: number;
  onboardingCompleted: boolean;
}

export interface CareerStep {
  id: string;
  level: 'beginner' | 'intermediate' | 'advanced';
  title: string;
  description: string;
  estimatedTime: string;
  completed: boolean;
  checklist: {
    id: string;
    task: string;
    completed: boolean;
  }[];
}