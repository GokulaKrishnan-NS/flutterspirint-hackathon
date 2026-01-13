import React, { useState, useEffect } from 'react';
import { BottomNav, NavScreen } from './components/BottomNav';
import { HomeScreen } from './components/screens/HomeScreen';
import { CalendarScreen } from './components/screens/CalendarScreen';
import { AddTaskScreen } from './components/screens/AddTaskScreen';
import { TaskListScreen } from './components/screens/TaskListScreen';
import { InsightsScreen } from './components/screens/InsightsScreen';
import { CareerScreen } from './components/screens/CareerScreen';
import { OnboardingScreen } from './components/screens/OnboardingScreen';
import { 
  Task, 
  WeeklyStats, 
  LoadLevel, 
  UserProfile, 
  Stream, 
  CareerGoal,
  TaskStatus,
  DayLoad,
  CareerStep
} from './types';
import { 
  generateMockTasks, 
  generateMonthData, 
  mockAchievements,
  careerRoadmap 
} from './utils/mockData';
import { Toaster } from './components/ui/sonner';
import { toast } from 'sonner@2.0.3';

export default function App() {
  const [currentScreen, setCurrentScreen] = useState<NavScreen>('home');
  const [showAddTask, setShowAddTask] = useState(false);
  const [tasks, setTasks] = useState<Task[]>(generateMockTasks());
  const [currentMonth, setCurrentMonth] = useState(new Date().getMonth());
  const [currentYear, setCurrentYear] = useState(new Date().getFullYear());
  const [userProfile, setUserProfile] = useState<UserProfile>({
    streak: 5,
    points: 420,
    onboardingCompleted: false,
  });
  const [careerSteps, setCareerSteps] = useState<CareerStep[]>([]);

  // Calculate weekly stats
  const calculateWeeklyStats = (): WeeklyStats => {
    const now = new Date();
    const weekStart = new Date(now);
    weekStart.setDate(now.getDate() - now.getDay());
    weekStart.setHours(0, 0, 0, 0);
    
    const weekEnd = new Date(weekStart);
    weekEnd.setDate(weekStart.getDate() + 7);

    const weekTasks = tasks.filter(
      task => task.deadline >= weekStart && task.deadline < weekEnd
    );

    const heavyTaskCount = weekTasks.filter(t => t.effort === 'heavy').length;
    const completedCount = weekTasks.filter(t => t.status === 'completed').length;
    const completionRate = weekTasks.length > 0 
      ? (completedCount / weekTasks.length) * 100 
      : 0;

    let loadLevel: LoadLevel = 'safe';
    if (heavyTaskCount >= 3 || weekTasks.length >= 10) {
      loadLevel = 'overload';
    } else if (heavyTaskCount >= 2 || weekTasks.length >= 6) {
      loadLevel = 'heavy';
    }

    return {
      loadLevel,
      comparison: 'heavier', // This would be calculated from historical data
      heavyTaskCount,
      totalTaskCount: weekTasks.length,
      completionRate,
    };
  };

  const handleAddTask = (newTask: Omit<Task, 'id' | 'createdAt'>) => {
    const task: Task = {
      ...newTask,
      id: Date.now().toString(),
      createdAt: new Date(),
    };
    setTasks([...tasks, task]);
    setShowAddTask(false);
    setCurrentScreen('home');
    toast.success('Task added successfully! 🎉');
  };

  const handleUpdateTaskStatus = (taskId: string, status: TaskStatus) => {
    setTasks(tasks.map(task => 
      task.id === taskId ? { ...task, status } : task
    ));
    
    if (status === 'completed') {
      toast.success('Task completed! Keep it up! 💪');
      setUserProfile(prev => ({ 
        ...prev, 
        points: prev.points + 10 
      }));
    }
  };

  const handleToggleChecklistItem = (stepId: string, itemId: string) => {
    setCareerSteps(prevSteps => 
      prevSteps.map(step => {
        if (step.id === stepId) {
          const updatedChecklist = step.checklist.map(item =>
            item.id === itemId ? { ...item, completed: !item.completed } : item
          );
          const allCompleted = updatedChecklist.every(item => item.completed);
          return {
            ...step,
            checklist: updatedChecklist,
            completed: allCompleted,
          };
        }
        return step;
      })
    );
    
    toast.success('Progress updated! 🎯');
    setUserProfile(prev => ({ 
      ...prev, 
      points: prev.points + 5 
    }));
  };

  const handleOnboardingComplete = (name: string, stream: Stream, careerGoal: CareerGoal) => {
    setUserProfile({
      ...userProfile,
      name,
      stream,
      careerGoal,
      onboardingCompleted: true,
    });
    
    // Initialize career steps based on selected goal
    if (careerRoadmap[careerGoal]) {
      setCareerSteps(careerRoadmap[careerGoal]);
    }
    
    toast.success(`Welcome ${name}! Let's achieve your goal of becoming a ${careerGoal}! 🚀`);
  };

  const upcomingTasks = [...tasks]
    .filter(t => t.status !== 'completed')
    .sort((a, b) => a.deadline.getTime() - b.deadline.getTime());

  const monthData = generateMonthData(tasks, currentYear, currentMonth);
  const weeklyStats = calculateWeeklyStats();

  // Show onboarding if not completed
  if (!userProfile.onboardingCompleted) {
    return <OnboardingScreen onComplete={handleOnboardingComplete} />;
  }

  // Show Add Task screen
  if (showAddTask) {
    return (
      <>
        <AddTaskScreen 
          onBack={() => setShowAddTask(false)} 
          onSave={handleAddTask}
        />
        <Toaster position="top-center" />
      </>
    );
  }

  return (
    <div className="min-h-screen bg-background">
      {/* Screen Content */}
      {currentScreen === 'home' && (
        <HomeScreen
          userName={userProfile.name}
          weeklyStats={weeklyStats}
          upcomingTasks={upcomingTasks}
          onAddTask={() => setShowAddTask(true)}
        />
      )}
      
      {currentScreen === 'calendar' && (
        <CalendarScreen
          monthData={monthData}
          currentMonth={currentMonth}
          currentYear={currentYear}
          onMonthChange={(month, year) => {
            setCurrentMonth(month);
            setCurrentYear(year);
          }}
        />
      )}
      
      {currentScreen === 'tasks' && (
        <TaskListScreen
          tasks={tasks}
          onUpdateTaskStatus={handleUpdateTaskStatus}
        />
      )}
      
      {currentScreen === 'insights' && (
        <InsightsScreen tasks={tasks} />
      )}
      
      {currentScreen === 'career' && (
        <CareerScreen
          userProfile={userProfile}
          careerSteps={careerSteps}
          achievements={mockAchievements}
          onToggleChecklistItem={handleToggleChecklistItem}
        />
      )}

      {/* Bottom Navigation */}
      <BottomNav
        currentScreen={currentScreen}
        onNavigate={setCurrentScreen}
      />

      {/* Toast Notifications */}
      <Toaster position="top-center" />
    </div>
  );
}