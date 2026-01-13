import { useState, useEffect } from 'react';
import { Home } from './components/Home';
import { CalendarView } from './components/CalendarView';
import { AddTask } from './components/AddTask';
import { TaskList } from './components/TaskList';
import { Insights } from './components/Insights';
import { Career } from './components/Career';
import { Onboarding } from './components/Onboarding';
import { Navigation } from './components/Navigation';

export interface Task {
  id: string;
  name: string;
  subject: string;
  deadline: string;
  effort: 'light' | 'medium' | 'heavy';
  status: 'not-started' | 'in-progress' | 'completed';
  createdAt: string;
}

export interface UserProfile {
  stream: string;
  careerGoal: string;
  streak: number;
  points: number;
  lastActivityDate: string;
  onboarded: boolean;
}

export default function App() {
  const [currentScreen, setCurrentScreen] = useState<string>('loading');
  const [tasks, setTasks] = useState<Task[]>([]);
  const [userProfile, setUserProfile] = useState<UserProfile | null>(null);

  // Load data from localStorage
  useEffect(() => {
    const storedTasks = localStorage.getItem('tasks');
    const storedProfile = localStorage.getItem('userProfile');

    if (storedTasks) {
      setTasks(JSON.parse(storedTasks));
    }

    if (storedProfile) {
      const profile = JSON.parse(storedProfile);
      setUserProfile(profile);
      setCurrentScreen(profile.onboarded ? 'home' : 'onboarding');
    } else {
      setCurrentScreen('onboarding');
    }
  }, []);

  // Save tasks to localStorage
  useEffect(() => {
    if (tasks.length > 0 || localStorage.getItem('tasks')) {
      localStorage.setItem('tasks', JSON.stringify(tasks));
    }
  }, [tasks]);

  // Save profile to localStorage
  useEffect(() => {
    if (userProfile) {
      localStorage.setItem('userProfile', JSON.stringify(userProfile));
    }
  }, [userProfile]);

  const handleOnboardingComplete = (stream: string, careerGoal: string) => {
    const newProfile: UserProfile = {
      stream,
      careerGoal,
      streak: 0,
      points: 0,
      lastActivityDate: new Date().toISOString(),
      onboarded: true,
    };
    setUserProfile(newProfile);
    setCurrentScreen('home');
  };

  const addTask = (task: Omit<Task, 'id' | 'createdAt'>) => {
    const newTask: Task = {
      ...task,
      id: Date.now().toString(),
      createdAt: new Date().toISOString(),
    };
    setTasks([...tasks, newTask]);
    
    // Update streak and points
    if (userProfile) {
      updateActivity();
    }
    
    setCurrentScreen('home');
  };

  const updateTask = (id: string, updates: Partial<Task>) => {
    setTasks(tasks.map(task => 
      task.id === id ? { ...task, ...updates } : task
    ));
    
    // Award points for completing tasks
    if (updates.status === 'completed' && userProfile) {
      const task = tasks.find(t => t.id === id);
      const effortPoints = {
        light: 10,
        medium: 20,
        heavy: 30,
      };
      const points = task ? effortPoints[task.effort] : 0;
      setUserProfile({
        ...userProfile,
        points: userProfile.points + points,
      });
      updateActivity();
    }
  };

  const deleteTask = (id: string) => {
    setTasks(tasks.filter(task => task.id !== id));
  };

  const updateActivity = () => {
    if (!userProfile) return;
    
    const today = new Date().toISOString().split('T')[0];
    const lastActivity = userProfile.lastActivityDate.split('T')[0];
    
    if (today !== lastActivity) {
      const yesterday = new Date();
      yesterday.setDate(yesterday.getDate() - 1);
      const yesterdayStr = yesterday.toISOString().split('T')[0];
      
      const newStreak = lastActivity === yesterdayStr 
        ? userProfile.streak + 1 
        : 1;
      
      setUserProfile({
        ...userProfile,
        streak: newStreak,
        lastActivityDate: new Date().toISOString(),
      });
    }
  };

  if (currentScreen === 'loading') {
    return (
      <div className="min-h-screen bg-gradient-to-br from-slate-50 to-blue-50 flex items-center justify-center">
        <div className="text-lg text-slate-600">Loading...</div>
      </div>
    );
  }

  if (currentScreen === 'onboarding') {
    return <Onboarding onComplete={handleOnboardingComplete} />;
  }

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 to-blue-50">
      <div className="max-w-4xl mx-auto pb-20">
        {currentScreen === 'home' && (
          <Home 
            tasks={tasks} 
            userProfile={userProfile}
            onAddTask={() => setCurrentScreen('add-task')} 
          />
        )}
        {currentScreen === 'calendar' && (
          <CalendarView tasks={tasks} />
        )}
        {currentScreen === 'add-task' && (
          <AddTask 
            onAdd={addTask}
            onCancel={() => setCurrentScreen('home')}
          />
        )}
        {currentScreen === 'tasks' && (
          <TaskList 
            tasks={tasks}
            onUpdateTask={updateTask}
            onDeleteTask={deleteTask}
          />
        )}
        {currentScreen === 'insights' && (
          <Insights tasks={tasks} />
        )}
        {currentScreen === 'career' && (
          <Career userProfile={userProfile} />
        )}
      </div>

      <Navigation 
        currentScreen={currentScreen}
        onNavigate={setCurrentScreen}
      />
    </div>
  );
}
