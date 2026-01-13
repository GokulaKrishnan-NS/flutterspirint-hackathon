import { Plus, TrendingUp, TrendingDown, Minus } from 'lucide-react';
import { Task, UserProfile } from '../App';
import { StreakCounter } from './StreakCounter';

interface HomeProps {
  tasks: Task[];
  userProfile: UserProfile | null;
  onAddTask: () => void;
}

export function Home({ tasks, userProfile, onAddTask }: HomeProps) {
  // Calculate weekly load
  const now = new Date();
  const weekStart = new Date(now);
  weekStart.setDate(now.getDate() - now.getDay());
  weekStart.setHours(0, 0, 0, 0);
  
  const weekEnd = new Date(weekStart);
  weekEnd.setDate(weekStart.getDate() + 7);

  const lastWeekStart = new Date(weekStart);
  lastWeekStart.setDate(weekStart.getDate() - 7);

  const thisWeekTasks = tasks.filter(task => {
    const deadline = new Date(task.deadline);
    return deadline >= weekStart && deadline < weekEnd && task.status !== 'completed';
  });

  const lastWeekTasks = tasks.filter(task => {
    const deadline = new Date(task.deadline);
    return deadline >= lastWeekStart && deadline < weekStart && task.status !== 'completed';
  });

  const calculateLoad = (taskList: Task[]) => {
    const weights = { light: 1, medium: 2, heavy: 3 };
    return taskList.reduce((sum, task) => sum + weights[task.effort], 0);
  };

  const thisWeekLoad = calculateLoad(thisWeekTasks);
  const lastWeekLoad = calculateLoad(lastWeekTasks);
  const maxLoad = 20; // Maximum expected load for visualization
  const loadPercentage = Math.min((thisWeekLoad / maxLoad) * 100, 100);

  // Determine load status
  const getLoadStatus = (load: number) => {
    if (load <= 5) return { color: 'green', label: 'Safe', bgColor: 'bg-green-500', textColor: 'text-green-600' };
    if (load <= 12) return { color: 'yellow', label: 'Heavy', bgColor: 'bg-yellow-500', textColor: 'text-yellow-600' };
    return { color: 'red', label: 'Overload', bgColor: 'bg-red-500', textColor: 'text-red-600' };
  };

  const loadStatus = getLoadStatus(thisWeekLoad);

  const getTrend = () => {
    if (thisWeekLoad > lastWeekLoad) return { icon: TrendingUp, text: 'heavier than last week', color: 'text-red-600' };
    if (thisWeekLoad < lastWeekLoad) return { icon: TrendingDown, text: 'lighter than last week', color: 'text-green-600' };
    return { icon: Minus, text: 'same as last week', color: 'text-slate-600' };
  };

  const trend = getTrend();
  const TrendIcon = trend.icon;

  // Upcoming deadlines (next 3 days)
  const threeDaysFromNow = new Date();
  threeDaysFromNow.setDate(now.getDate() + 3);
  
  const upcomingTasks = tasks
    .filter(task => {
      const deadline = new Date(task.deadline);
      return deadline >= now && deadline <= threeDaysFromNow && task.status !== 'completed';
    })
    .sort((a, b) => new Date(a.deadline).getTime() - new Date(b.deadline).getTime())
    .slice(0, 3);

  return (
    <div className="p-4 pt-6">
      {/* Header with Streak */}
      <div className="flex items-start justify-between mb-6">
        <div>
          <h1 className="text-3xl mb-1 text-slate-800">
            Hello! 👋
          </h1>
          <p className="text-slate-500">
            Here's your load at a glance
          </p>
        </div>
        {userProfile && <StreakCounter streak={userProfile.streak} points={userProfile.points} />}
      </div>

      {/* Weekly Load Meter Card */}
      <div className="bg-white rounded-2xl shadow-lg p-6 mb-4">
        <h2 className="text-xl mb-4 text-slate-800">
          Weekly Load Meter
        </h2>

        {/* Circular Progress */}
        <div className="flex items-center justify-center mb-6">
          <div className="relative w-48 h-48">
            <svg className="w-full h-full transform -rotate-90">
              {/* Background circle */}
              <circle
                cx="96"
                cy="96"
                r="80"
                fill="none"
                stroke="#e2e8f0"
                strokeWidth="16"
              />
              {/* Progress circle */}
              <circle
                cx="96"
                cy="96"
                r="80"
                fill="none"
                stroke={loadStatus.color === 'green' ? '#10b981' : loadStatus.color === 'yellow' ? '#f59e0b' : '#ef4444'}
                strokeWidth="16"
                strokeDasharray={`${loadPercentage * 5.03} 503`}
                strokeLinecap="round"
                className="transition-all duration-500"
              />
            </svg>
            <div className="absolute inset-0 flex flex-col items-center justify-center">
              <div className="text-4xl text-slate-800">{thisWeekLoad}</div>
              <div className={`text-sm ${loadStatus.textColor}`}>{loadStatus.label}</div>
            </div>
          </div>
        </div>

        {/* Status and Trend */}
        <div className="text-center mb-6">
          <div className="inline-flex items-center gap-2 text-slate-600">
            <TrendIcon className={`w-4 h-4 ${trend.color}`} />
            <span>This week is {trend.text}</span>
          </div>
        </div>

        {/* Add Task Button */}
        <button
          onClick={onAddTask}
          className="w-full bg-indigo-600 text-white py-3 rounded-xl hover:bg-indigo-700 transition-colors flex items-center justify-center gap-2"
        >
          <Plus className="w-5 h-5" />
          Add Task
        </button>
      </div>

      {/* Upcoming Deadlines */}
      {upcomingTasks.length > 0 && (
        <div className="bg-white rounded-2xl shadow-lg p-6">
          <h2 className="text-xl mb-4 text-slate-800">
            Coming Up Soon
          </h2>
          <div className="space-y-3">
            {upcomingTasks.map(task => {
              const deadline = new Date(task.deadline);
              const daysUntil = Math.ceil((deadline.getTime() - now.getTime()) / (1000 * 60 * 60 * 24));
              const effortColor = {
                light: 'bg-green-100 text-green-700',
                medium: 'bg-yellow-100 text-yellow-700',
                heavy: 'bg-red-100 text-red-700',
              };

              return (
                <div key={task.id} className="flex items-center justify-between p-3 bg-slate-50 rounded-lg">
                  <div className="flex-1">
                    <div className="text-slate-800 mb-1">{task.name}</div>
                    <div className="text-sm text-slate-500">{task.subject}</div>
                  </div>
                  <div className="flex items-center gap-2">
                    <span className={`px-3 py-1 rounded-full text-xs ${effortColor[task.effort]}`}>
                      {task.effort}
                    </span>
                    <span className="text-sm text-slate-600 whitespace-nowrap">
                      {daysUntil === 0 ? 'Today' : daysUntil === 1 ? 'Tomorrow' : `${daysUntil}d`}
                    </span>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      )}
    </div>
  );
}
