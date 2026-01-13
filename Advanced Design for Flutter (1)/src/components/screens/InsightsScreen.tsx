import React from 'react';
import { AlertCircle, TrendingUp, Calendar, Lightbulb } from 'lucide-react';
import { Card } from '../ui/card';
import { Task } from '../../types';

interface InsightsScreenProps {
  tasks: Task[];
}

export const InsightsScreen: React.FC<InsightsScreenProps> = ({ tasks }) => {
  const now = new Date();
  const twoDaysFromNow = new Date(now.getTime() + 2 * 24 * 60 * 60 * 1000);
  
  const heavyTasksIn48Hours = tasks.filter(
    task => task.effort === 'heavy' && 
    task.deadline <= twoDaysFromNow && 
    task.status !== 'completed'
  ).length;

  const overdueTasks = tasks.filter(
    task => task.deadline < now && task.status !== 'completed'
  ).length;

  const completionRate = tasks.length > 0
    ? Math.round((tasks.filter(t => t.status === 'completed').length / tasks.length) * 100)
    : 0;

  const tasksByDay = tasks.reduce((acc, task) => {
    const day = task.deadline.toDateString();
    acc[day] = (acc[day] || 0) + 1;
    return acc;
  }, {} as Record<string, number>);

  const overloadedDays = Object.entries(tasksByDay)
    .filter(([_, count]) => count >= 3)
    .map(([day]) => new Date(day));

  const mostCommonEffort = tasks.length > 0
    ? tasks.reduce((acc, task) => {
        acc[task.effort] = (acc[task.effort] || 0) + 1;
        return acc;
      }, {} as Record<string, number>)
    : {};

  const dominantEffort = Object.entries(mostCommonEffort).sort((a, b) => b[1] - a[1])[0];

  const insights = [
    {
      id: 1,
      type: 'warning',
      icon: AlertCircle,
      color: '#EF4444',
      bgColor: '#FEE2E2',
      title: `${heavyTasksIn48Hours} heavy tasks due within 48 hours`,
      description: 'Consider breaking these down into smaller chunks',
      show: heavyTasksIn48Hours > 0,
    },
    {
      id: 2,
      type: 'overload',
      icon: Calendar,
      color: '#F59E0B',
      bgColor: '#FEF3C7',
      title: overloadedDays.length > 0 
        ? `${overloadedDays[0].toLocaleDateString('en-US', { weekday: 'long', month: 'short', day: 'numeric' })} is overloaded`
        : 'Some days are overloaded',
      description: 'Try to redistribute tasks to lighter days',
      show: overloadedDays.length > 0,
    },
    {
      id: 3,
      type: 'success',
      icon: TrendingUp,
      color: '#10B981',
      bgColor: '#D1FAE5',
      title: `${completionRate}% completion rate`,
      description: completionRate >= 70 
        ? "You're doing great! Keep up the momentum" 
        : "Focus on completing one task at a time",
      show: tasks.length > 0,
    },
    {
      id: 4,
      type: 'info',
      icon: Lightbulb,
      color: '#4F46E5',
      bgColor: '#E0E7FF',
      title: overdueTasks > 0 
        ? `${overdueTasks} overdue tasks need attention`
        : 'All tasks are on track',
      description: overdueTasks > 0
        ? 'Start with the oldest overdue task first'
        : 'Great job staying on top of deadlines!',
      show: true,
    },
  ];

  const suggestions = [
    {
      id: 1,
      text: 'Morning is your most productive time',
      subtext: 'Schedule heavy tasks for 9-11 AM',
      show: dominantEffort && dominantEffort[0] === 'heavy',
    },
    {
      id: 2,
      text: 'Break down large tasks',
      subtext: 'Heavy tasks are easier when split into 2-3 smaller ones',
      show: tasks.filter(t => t.effort === 'heavy').length >= 3,
    },
    {
      id: 3,
      text: 'Batch similar subjects together',
      subtext: 'Work on related subjects back-to-back for better focus',
      show: true,
    },
  ];

  return (
    <div className="pb-20 px-4 pt-6 max-w-screen-lg mx-auto">
      {/* Header */}
      <div className="mb-6">
        <h1 className="mb-1">Insights</h1>
        <p style={{ color: '#717182' }}>Calm feedback on your load</p>
      </div>

      {/* Key Insights */}
      <div className="mb-6">
        <h3 className="mb-4">Current Situation</h3>
        <div className="space-y-3">
          {insights.filter(insight => insight.show).map((insight) => {
            const Icon = insight.icon;
            return (
              <Card
                key={insight.id}
                className="p-4 shadow-sm"
                style={{ backgroundColor: insight.bgColor }}
              >
                <div className="flex items-start gap-3">
                  <div
                    className="w-10 h-10 rounded-full flex items-center justify-center flex-shrink-0"
                    style={{ backgroundColor: insight.color }}
                  >
                    <Icon size={20} className="text-white" />
                  </div>
                  <div className="flex-1">
                    <h4 className="mb-1">{insight.title}</h4>
                    <p className="text-sm" style={{ color: '#717182' }}>
                      {insight.description}
                    </p>
                  </div>
                </div>
              </Card>
            );
          })}
        </div>
      </div>

      {/* Suggestions */}
      <div className="mb-6">
        <h3 className="mb-4">Gentle Suggestions</h3>
        <div className="space-y-3">
          {suggestions.filter(s => s.show).map((suggestion) => (
            <Card key={suggestion.id} className="p-4 shadow-sm">
              <div className="flex items-start gap-3">
                <div className="text-2xl">💡</div>
                <div className="flex-1">
                  <h4 className="mb-1">{suggestion.text}</h4>
                  <p className="text-sm" style={{ color: '#717182' }}>
                    {suggestion.subtext}
                  </p>
                </div>
              </div>
            </Card>
          ))}
        </div>
      </div>

      {/* Weekly Patterns */}
      <div>
        <h3 className="mb-4">Weekly Pattern</h3>
        <Card className="p-6 shadow-sm">
          <div className="space-y-4">
            <div className="flex items-center justify-between">
              <span style={{ color: '#717182' }}>Active Tasks</span>
              <span style={{ fontWeight: 600 }}>
                {tasks.filter(t => t.status !== 'completed').length}
              </span>
            </div>
            <div className="flex items-center justify-between">
              <span style={{ color: '#717182' }}>Completed This Week</span>
              <span style={{ fontWeight: 600, color: '#10B981' }}>
                {tasks.filter(t => t.status === 'completed').length}
              </span>
            </div>
            <div className="flex items-center justify-between">
              <span style={{ color: '#717182' }}>Average Load</span>
              <span style={{ fontWeight: 600 }}>
                {tasks.length > 0 ? (tasks.length / 7).toFixed(1) : '0'} tasks/day
              </span>
            </div>
          </div>
        </Card>
      </div>

      {tasks.length === 0 && (
        <div className="text-center py-12">
          <div className="text-6xl mb-4">📊</div>
          <h3 className="mb-2">No insights yet</h3>
          <p style={{ color: '#717182' }}>
            Add some tasks to see personalized insights
          </p>
        </div>
      )}
    </div>
  );
};
