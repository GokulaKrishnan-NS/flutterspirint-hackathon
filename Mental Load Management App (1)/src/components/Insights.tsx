import { AlertCircle, Calendar, TrendingUp, Lightbulb } from 'lucide-react';
import { Task } from '../App';

interface InsightsProps {
  tasks: Task[];
}

export function Insights({ tasks }: InsightsProps) {
  const now = new Date();

  // Calculate insights
  const incompleteTasks = tasks.filter(task => task.status !== 'completed');

  // Heavy tasks due within 48 hours
  const twoDaysFromNow = new Date();
  twoDaysFromNow.setHours(now.getHours() + 48);
  
  const heavyTasksSoon = incompleteTasks.filter(task => {
    const deadline = new Date(task.deadline);
    return task.effort === 'heavy' && deadline >= now && deadline <= twoDaysFromNow;
  });

  // Find overloaded days (more than 6 load points in one day)
  const dayLoads = new Map<string, { load: number; tasks: Task[] }>();
  
  incompleteTasks.forEach(task => {
    const dateKey = task.deadline.split('T')[0];
    const weights = { light: 1, medium: 2, heavy: 3 };
    const load = weights[task.effort];
    
    if (!dayLoads.has(dateKey)) {
      dayLoads.set(dateKey, { load: 0, tasks: [] });
    }
    
    const dayData = dayLoads.get(dateKey)!;
    dayData.load += load;
    dayData.tasks.push(task);
  });

  const overloadedDays = Array.from(dayLoads.entries())
    .filter(([_, data]) => data.load > 6)
    .map(([date, data]) => ({
      date: new Date(date + 'T12:00:00'),
      load: data.load,
      taskCount: data.tasks.length,
    }))
    .sort((a, b) => a.date.getTime() - b.date.getTime());

  // Task completion rate
  const completedTasks = tasks.filter(task => task.status === 'completed');
  const completionRate = tasks.length > 0 
    ? Math.round((completedTasks.length / tasks.length) * 100) 
    : 0;

  // Upcoming week load
  const weekFromNow = new Date();
  weekFromNow.setDate(now.getDate() + 7);
  
  const upcomingWeekTasks = incompleteTasks.filter(task => {
    const deadline = new Date(task.deadline);
    return deadline >= now && deadline <= weekFromNow;
  });

  const insights = [];

  // Heavy tasks soon
  if (heavyTasksSoon.length > 0) {
    insights.push({
      icon: AlertCircle,
      color: 'red',
      title: `${heavyTasksSoon.length} heavy ${heavyTasksSoon.length === 1 ? 'task' : 'tasks'} due within 48 hours`,
      description: 'Consider breaking them down into smaller steps',
    });
  }

  // Overloaded days
  if (overloadedDays.length > 0) {
    const day = overloadedDays[0];
    const dayName = day.date.toLocaleDateString('en-US', { weekday: 'long', month: 'short', day: 'numeric' });
    insights.push({
      icon: Calendar,
      color: 'orange',
      title: `${dayName} is overloaded`,
      description: `${day.taskCount} tasks with load of ${day.load}. Try to spread them out if possible`,
    });
  }

  // Completion rate
  if (completionRate >= 70) {
    insights.push({
      icon: TrendingUp,
      color: 'green',
      title: `Great progress! ${completionRate}% completion rate`,
      description: "You're managing your workload really well",
    });
  } else if (tasks.length > 5 && completionRate < 30) {
    insights.push({
      icon: Lightbulb,
      color: 'blue',
      title: 'Focus on completing tasks',
      description: 'Try marking some tasks as in-progress to build momentum',
    });
  }

  // Upcoming week
  if (upcomingWeekTasks.length > 0) {
    insights.push({
      icon: Calendar,
      color: 'blue',
      title: `${upcomingWeekTasks.length} ${upcomingWeekTasks.length === 1 ? 'task' : 'tasks'} due this week`,
      description: 'Plan your time wisely to stay on track',
    });
  }

  // Default positive message
  if (insights.length === 0) {
    insights.push({
      icon: Lightbulb,
      color: 'green',
      title: "You're doing great!",
      description: 'Your workload looks balanced right now',
    });
  }

  const colorClasses = {
    red: {
      bg: 'bg-red-50',
      icon: 'text-red-500',
      text: 'text-red-900',
    },
    orange: {
      bg: 'bg-orange-50',
      icon: 'text-orange-500',
      text: 'text-orange-900',
    },
    yellow: {
      bg: 'bg-yellow-50',
      icon: 'text-yellow-500',
      text: 'text-yellow-900',
    },
    green: {
      bg: 'bg-green-50',
      icon: 'text-green-500',
      text: 'text-green-900',
    },
    blue: {
      bg: 'bg-indigo-50',
      icon: 'text-indigo-500',
      text: 'text-indigo-900',
    },
  };

  return (
    <div className="p-4 pt-6">
      <div className="mb-6">
        <h1 className="text-3xl mb-1 text-slate-800">
          Insights
        </h1>
        <p className="text-slate-500">
          Calm feedback on your workload
        </p>
      </div>

      <div className="space-y-4">
        {insights.map((insight, index) => {
          const Icon = insight.icon;
          const colors = colorClasses[insight.color as keyof typeof colorClasses];

          return (
            <div
              key={index}
              className={`${colors.bg} rounded-2xl p-6 shadow-sm`}
            >
              <div className="flex gap-4">
                <div className={`flex-shrink-0 ${colors.icon}`}>
                  <Icon className="w-6 h-6" />
                </div>
                <div>
                  <h3 className={`${colors.text} mb-1`}>
                    {insight.title}
                  </h3>
                  <p className="text-slate-600 text-sm">
                    {insight.description}
                  </p>
                </div>
              </div>
            </div>
          );
        })}
      </div>

      {/* Stats Summary */}
      <div className="mt-6 bg-white rounded-2xl shadow-lg p-6">
        <h2 className="text-lg mb-4 text-slate-800">
          Quick Stats
        </h2>
        <div className="grid grid-cols-2 gap-4">
          <div className="text-center p-4 bg-slate-50 rounded-xl">
            <div className="text-2xl text-slate-800 mb-1">{tasks.length}</div>
            <div className="text-sm text-slate-500">Total Tasks</div>
          </div>
          <div className="text-center p-4 bg-slate-50 rounded-xl">
            <div className="text-2xl text-slate-800 mb-1">{completedTasks.length}</div>
            <div className="text-sm text-slate-500">Completed</div>
          </div>
          <div className="text-center p-4 bg-slate-50 rounded-xl">
            <div className="text-2xl text-slate-800 mb-1">{incompleteTasks.length}</div>
            <div className="text-sm text-slate-500">In Progress</div>
          </div>
          <div className="text-center p-4 bg-slate-50 rounded-xl">
            <div className="text-2xl text-slate-800 mb-1">{completionRate}%</div>
            <div className="text-sm text-slate-500">Completion</div>
          </div>
        </div>
      </div>
    </div>
  );
}
