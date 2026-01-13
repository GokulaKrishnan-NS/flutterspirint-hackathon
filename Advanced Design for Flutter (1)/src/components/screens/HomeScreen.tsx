import React from 'react';
import { Plus, TrendingUp, TrendingDown, Minus, Sparkles } from 'lucide-react';
import { Card } from '../ui/card';
import { Button } from '../ui/button';
import { Badge } from '../ui/badge';
import { LoadMeter } from '../LoadMeter';
import { Task, WeeklyStats } from '../../types';

interface HomeScreenProps {
  userName?: string;
  weeklyStats: WeeklyStats;
  upcomingTasks: Task[];
  onAddTask: () => void;
}

export const HomeScreen: React.FC<HomeScreenProps> = ({
  userName,
  weeklyStats,
  upcomingTasks,
  onAddTask,
}) => {
  const getTimeBasedGreeting = () => {
    const hour = new Date().getHours();
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  };

  const getMotivationalMessage = () => {
    const messages = [
      'Have a productive day!',
      'You\'ve got this!',
      'Make today count!',
      'Stay focused and amazing!',
      'Great things ahead!',
    ];
    return messages[new Date().getDate() % messages.length];
  };

  const getComparisonIcon = () => {
    switch (weeklyStats.comparison) {
      case 'heavier':
        return <TrendingUp size={16} />;
      case 'lighter':
        return <TrendingDown size={16} />;
      case 'same':
        return <Minus size={16} />;
    }
  };

  const getComparisonText = () => {
    switch (weeklyStats.comparison) {
      case 'heavier':
        return 'heavier than last week';
      case 'lighter':
        return 'lighter than last week';
      case 'same':
        return 'same as last week';
    }
  };

  const getLoadColor = () => {
    switch (weeklyStats.loadLevel) {
      case 'safe':
        return '#10B981';
      case 'heavy':
        return '#F59E0B';
      case 'overload':
        return '#EF4444';
    }
  };

  const getEffortColor = (effort: string) => {
    switch (effort) {
      case 'light':
        return 'bg-emerald-100 text-emerald-700';
      case 'medium':
        return 'bg-amber-100 text-amber-700';
      case 'heavy':
        return 'bg-red-100 text-red-700';
      default:
        return 'bg-gray-100 text-gray-700';
    }
  };

  const formatDeadline = (date: Date) => {
    const now = new Date();
    const diff = date.getTime() - now.getTime();
    const days = Math.ceil(diff / (1000 * 60 * 60 * 24));
    
    if (days === 0) return 'Today';
    if (days === 1) return 'Tomorrow';
    if (days < 0) return 'Overdue';
    return `${days} days`;
  };

  return (
    <div className="pb-20 px-4 pt-6 max-w-screen-lg mx-auto">
      {/* Personalized Header */}
      <Card 
        className="p-6 mb-6 shadow-md border-0" 
        style={{ 
          background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
        }}
      >
        <div className="flex items-center gap-3 text-white">
          <div className="w-14 h-14 rounded-full flex items-center justify-center text-2xl" 
               style={{ backgroundColor: 'rgba(255, 255, 255, 0.2)' }}>
            👋
          </div>
          <div className="flex-1">
            <div className="flex items-center gap-2 mb-1">
              <h2 className="text-white">{getTimeBasedGreeting()}{userName ? `, ${userName}` : ''}!</h2>
              <Sparkles size={20} className="text-yellow-300" />
            </div>
            <p className="text-sm opacity-90">{getMotivationalMessage()}</p>
          </div>
        </div>
      </Card>

      {/* Weekly Load Card */}
      <Card className="p-6 mb-6 shadow-sm">
        <div className="flex flex-col items-center">
          <h3 className="mb-4">Weekly Load Meter</h3>
          
          <LoadMeter 
            level={weeklyStats.loadLevel} 
            percentage={Math.round(weeklyStats.completionRate)} 
          />
          
          <div className="flex items-center gap-2 mt-4" style={{ color: '#717182' }}>
            {getComparisonIcon()}
            <span className="text-sm">This week is {getComparisonText()}</span>
          </div>

          <div className="grid grid-cols-3 gap-4 mt-6 w-full">
            <div className="text-center">
              <div className="text-2xl" style={{ fontWeight: 600 }}>
                {weeklyStats.totalTaskCount}
              </div>
              <div className="text-xs mt-1" style={{ color: '#717182' }}>
                Total Tasks
              </div>
            </div>
            <div className="text-center">
              <div className="text-2xl" style={{ fontWeight: 600, color: '#EF4444' }}>
                {weeklyStats.heavyTaskCount}
              </div>
              <div className="text-xs mt-1" style={{ color: '#717182' }}>
                Heavy Tasks
              </div>
            </div>
            <div className="text-center">
              <div className="text-2xl" style={{ fontWeight: 600, color: getLoadColor() }}>
                {Math.round(weeklyStats.completionRate)}%
              </div>
              <div className="text-xs mt-1" style={{ color: '#717182' }}>
                Complete
              </div>
            </div>
          </div>
        </div>
      </Card>

      {/* Add Task Button */}
      <Button
        onClick={onAddTask}
        className="w-full mb-6 h-12"
        style={{ backgroundColor: '#4F46E5' }}
      >
        <Plus size={20} className="mr-2" />
        Add Task
      </Button>

      {/* Upcoming Tasks */}
      <div className="mb-6">
        <h3 className="mb-4">Upcoming Deadlines</h3>
        <div className="space-y-3">
          {upcomingTasks.slice(0, 5).map((task) => (
            <Card key={task.id} className="p-4 shadow-sm hover:shadow-md transition-shadow">
              <div className="flex items-start justify-between">
                <div className="flex-1">
                  <h4 className="mb-1">{task.title}</h4>
                  <p className="text-sm" style={{ color: '#717182' }}>
                    {task.subject}
                  </p>
                </div>
                <div className="flex flex-col items-end gap-2 ml-4">
                  <Badge
                    variant="outline"
                    className={getEffortColor(task.effort)}
                  >
                    {task.effort}
                  </Badge>
                  <span className="text-xs" style={{ color: '#717182' }}>
                    {formatDeadline(task.deadline)}
                  </span>
                </div>
              </div>
            </Card>
          ))}
        </div>
      </div>

      {/* Quick Stats */}
      <Card className="p-4 shadow-sm" style={{ backgroundColor: '#F0F9FF' }}>
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 rounded-full flex items-center justify-center" style={{ backgroundColor: '#4F46E5' }}>
            <span className="text-white text-xl">💡</span>
          </div>
          <div className="flex-1">
            <h4 className="mb-1">Keep it up!</h4>
            <p className="text-sm" style={{ color: '#717182' }}>
              You're managing your load well this week
            </p>
          </div>
        </div>
      </Card>
    </div>
  );
};