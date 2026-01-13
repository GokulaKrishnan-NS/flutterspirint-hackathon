import React, { useState } from 'react';
import { ChevronLeft, ChevronRight } from 'lucide-react';
import { Card } from '../ui/card';
import { Button } from '../ui/button';
import { Sheet, SheetContent, SheetHeader, SheetTitle } from '../ui/sheet';
import { DayLoad, Task } from '../../types';
import { Badge } from '../ui/badge';

interface CalendarScreenProps {
  monthData: DayLoad[];
  currentMonth: number;
  currentYear: number;
  onMonthChange: (month: number, year: number) => void;
}

export const CalendarScreen: React.FC<CalendarScreenProps> = ({
  monthData,
  currentMonth,
  currentYear,
  onMonthChange,
}) => {
  const [selectedDay, setSelectedDay] = useState<DayLoad | null>(null);

  const monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  const weekDays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  const handlePrevMonth = () => {
    if (currentMonth === 0) {
      onMonthChange(11, currentYear - 1);
    } else {
      onMonthChange(currentMonth - 1, currentYear);
    }
  };

  const handleNextMonth = () => {
    if (currentMonth === 11) {
      onMonthChange(0, currentYear + 1);
    } else {
      onMonthChange(currentMonth + 1, currentYear);
    }
  };

  const getLoadColor = (level: string) => {
    switch (level) {
      case 'safe':
        return '#D1FAE5';
      case 'heavy':
        return '#FEF3C7';
      case 'overload':
        return '#FEE2E2';
      default:
        return '#F3F4F6';
    }
  };

  const getLoadIntensity = (taskCount: number) => {
    if (taskCount === 0) return 0.1;
    if (taskCount === 1) return 0.4;
    if (taskCount === 2) return 0.7;
    return 1;
  };

  const firstDayOfMonth = new Date(currentYear, currentMonth, 1).getDay();
  const emptyDays = Array(firstDayOfMonth).fill(null);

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
    return date.toLocaleDateString('en-US', { 
      month: 'short', 
      day: 'numeric',
      hour: '2-digit',
      minute: '2-digit'
    });
  };

  return (
    <div className="pb-20 px-4 pt-6 max-w-screen-lg mx-auto">
      {/* Header */}
      <div className="mb-6">
        <h1 className="mb-1">Mental Load Calendar</h1>
        <p style={{ color: '#717182' }}>Visualize your stress at a glance</p>
      </div>

      {/* Month Navigation */}
      <Card className="p-4 mb-6 shadow-sm">
        <div className="flex items-center justify-between mb-4">
          <Button
            variant="ghost"
            size="sm"
            onClick={handlePrevMonth}
            className="h-8 w-8 p-0"
          >
            <ChevronLeft size={20} />
          </Button>
          <h3>
            {monthNames[currentMonth]} {currentYear}
          </h3>
          <Button
            variant="ghost"
            size="sm"
            onClick={handleNextMonth}
            className="h-8 w-8 p-0"
          >
            <ChevronRight size={20} />
          </Button>
        </div>

        {/* Week Days Header */}
        <div className="grid grid-cols-7 gap-1 mb-2">
          {weekDays.map((day) => (
            <div
              key={day}
              className="text-center text-xs py-2"
              style={{ color: '#717182', fontWeight: 600 }}
            >
              {day}
            </div>
          ))}
        </div>

        {/* Calendar Grid */}
        <div className="grid grid-cols-7 gap-1">
          {emptyDays.map((_, index) => (
            <div key={`empty-${index}`} className="aspect-square" />
          ))}
          {monthData.map((dayLoad, index) => {
            const day = dayLoad.date.getDate();
            const isToday = dayLoad.date.toDateString() === new Date().toDateString();
            const backgroundColor = getLoadColor(dayLoad.loadLevel);
            const opacity = dayLoad.taskCount > 0 ? getLoadIntensity(dayLoad.taskCount) : 0.3;

            return (
              <button
                key={index}
                onClick={() => setSelectedDay(dayLoad)}
                className="aspect-square rounded-lg flex flex-col items-center justify-center relative transition-all hover:scale-105 hover:shadow-md"
                style={{
                  backgroundColor,
                  opacity,
                  border: isToday ? '3px solid #4F46E5' : '1px solid #E5E7EB',
                }}
              >
                <span
                  className="text-base"
                  style={{
                    fontWeight: isToday ? 700 : dayLoad.taskCount > 0 ? 600 : 400,
                    color: dayLoad.taskCount > 0 ? '#1F2937' : '#6B7280',
                  }}
                >
                  {day}
                </span>
                {dayLoad.taskCount > 0 && (
                  <div 
                    className="absolute bottom-1 w-5 h-5 rounded-full flex items-center justify-center text-xs"
                    style={{ 
                      backgroundColor: '#4F46E5',
                      color: 'white',
                      fontWeight: 600,
                    }}
                  >
                    {dayLoad.taskCount}
                  </div>
                )}
              </button>
            );
          })}
        </div>

        {/* Legend */}
        <div className="flex items-center justify-center gap-4 mt-6 text-xs">
          <div className="flex items-center gap-2">
            <div
              className="w-4 h-4 rounded"
              style={{ backgroundColor: '#D1FAE5' }}
            />
            <span style={{ color: '#717182' }}>Safe</span>
          </div>
          <div className="flex items-center gap-2">
            <div
              className="w-4 h-4 rounded"
              style={{ backgroundColor: '#FEF3C7' }}
            />
            <span style={{ color: '#717182' }}>Heavy</span>
          </div>
          <div className="flex items-center gap-2">
            <div
              className="w-4 h-4 rounded"
              style={{ backgroundColor: '#FEE2E2' }}
            />
            <span style={{ color: '#717182' }}>Overload</span>
          </div>
        </div>
      </Card>

      {/* Day Details Sheet */}
      <Sheet open={!!selectedDay} onOpenChange={() => setSelectedDay(null)}>
        <SheetContent side="bottom" className="h-[80vh]">
          <SheetHeader>
            <SheetTitle>
              {selectedDay?.date.toLocaleDateString('en-US', {
                weekday: 'long',
                month: 'long',
                day: 'numeric',
              })}
            </SheetTitle>
          </SheetHeader>
          
          <div className="mt-6">
            {selectedDay && selectedDay.tasks.length > 0 ? (
              <div className="space-y-3">
                {selectedDay.tasks.map((task) => (
                  <Card key={task.id} className="p-4">
                    <div className="flex items-start justify-between mb-2">
                      <h4>{task.title}</h4>
                      <Badge
                        variant="outline"
                        className={getEffortColor(task.effort)}
                      >
                        {task.effort}
                      </Badge>
                    </div>
                    <p className="text-sm mb-2" style={{ color: '#717182' }}>
                      {task.subject}
                    </p>
                    <div className="flex items-center justify-between text-xs" style={{ color: '#9CA3AF' }}>
                      <span>Due: {formatDeadline(task.deadline)}</span>
                      <Badge
                        variant="outline"
                        className={
                          task.status === 'completed'
                            ? 'bg-green-100 text-green-700'
                            : task.status === 'in_progress'
                            ? 'bg-blue-100 text-blue-700'
                            : 'bg-gray-100 text-gray-700'
                        }
                      >
                        {task.status.replace('_', ' ')}
                      </Badge>
                    </div>
                  </Card>
                ))}
              </div>
            ) : (
              <div className="text-center py-12">
                <div className="text-6xl mb-4">📅</div>
                <p style={{ color: '#717182' }}>No tasks for this day</p>
              </div>
            )}
          </div>
        </SheetContent>
      </Sheet>
    </div>
  );
};