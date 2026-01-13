import React, { useState } from 'react';
import { ArrowLeft, Calendar as CalendarIcon } from 'lucide-react';
import { Card } from '../ui/card';
import { Button } from '../ui/button';
import { Input } from '../ui/input';
import { Label } from '../ui/label';
import { Calendar } from '../ui/calendar';
import { Popover, PopoverContent, PopoverTrigger } from '../ui/popover';
import { EffortLevel, Task } from '../../types';

interface AddTaskScreenProps {
  onBack: () => void;
  onSave: (task: Omit<Task, 'id' | 'createdAt'>) => void;
}

export const AddTaskScreen: React.FC<AddTaskScreenProps> = ({ onBack, onSave }) => {
  const [title, setTitle] = useState('');
  const [subject, setSubject] = useState('');
  const [deadline, setDeadline] = useState<Date | undefined>(undefined);
  const [effort, setEffort] = useState<EffortLevel>('medium');

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    
    if (!title || !subject || !deadline) {
      alert('Please fill in all fields');
      return;
    }

    onSave({
      title,
      subject,
      deadline,
      effort,
      status: 'not_started',
    });

    // Reset form
    setTitle('');
    setSubject('');
    setDeadline(undefined);
    setEffort('medium');
  };

  const effortOptions: { value: EffortLevel; label: string; emoji: string; color: string }[] = [
    { value: 'light', label: 'Light', emoji: '🟢', color: '#10B981' },
    { value: 'medium', label: 'Medium', emoji: '🟡', color: '#F59E0B' },
    { value: 'heavy', label: 'Heavy', emoji: '🔴', color: '#EF4444' },
  ];

  return (
    <div className="pb-20 px-4 pt-6 max-w-screen-lg mx-auto">
      {/* Header */}
      <div className="flex items-center gap-4 mb-6">
        <Button
          variant="ghost"
          size="sm"
          onClick={onBack}
          className="h-10 w-10 p-0"
        >
          <ArrowLeft size={20} />
        </Button>
        <div>
          <h1 className="mb-1">Add Task</h1>
          <p style={{ color: '#717182' }}>Quick 10-second entry</p>
        </div>
      </div>

      {/* Form */}
      <form onSubmit={handleSubmit}>
        <Card className="p-6 shadow-sm mb-6">
          <div className="space-y-6">
            {/* Task Name */}
            <div>
              <Label htmlFor="title">Task Name</Label>
              <Input
                id="title"
                value={title}
                onChange={(e) => setTitle(e.target.value)}
                placeholder="e.g., Complete assignment"
                className="mt-2"
                required
              />
            </div>

            {/* Subject */}
            <div>
              <Label htmlFor="subject">Subject</Label>
              <Input
                id="subject"
                value={subject}
                onChange={(e) => setSubject(e.target.value)}
                placeholder="e.g., Computer Science"
                className="mt-2"
                required
              />
            </div>

            {/* Deadline */}
            <div>
              <Label>Deadline</Label>
              <Popover>
                <PopoverTrigger asChild>
                  <Button
                    variant="outline"
                    className="w-full justify-start text-left mt-2"
                  >
                    <CalendarIcon className="mr-2 h-4 w-4" />
                    {deadline ? (
                      deadline.toLocaleDateString('en-US', {
                        weekday: 'short',
                        month: 'short',
                        day: 'numeric',
                        year: 'numeric',
                      })
                    ) : (
                      <span style={{ color: '#717182' }}>Pick a date</span>
                    )}
                  </Button>
                </PopoverTrigger>
                <PopoverContent className="w-auto p-0" align="start">
                  <Calendar
                    mode="single"
                    selected={deadline}
                    onSelect={setDeadline}
                    initialFocus
                  />
                </PopoverContent>
              </Popover>
            </div>

            {/* Effort Level */}
            <div>
              <Label>Effort Level</Label>
              <div className="grid grid-cols-3 gap-3 mt-2">
                {effortOptions.map((option) => (
                  <button
                    key={option.value}
                    type="button"
                    onClick={() => setEffort(option.value)}
                    className="flex flex-col items-center justify-center p-4 rounded-lg border-2 transition-all"
                    style={{
                      borderColor: effort === option.value ? option.color : '#E5E7EB',
                      backgroundColor: effort === option.value ? `${option.color}15` : 'white',
                    }}
                  >
                    <span className="text-3xl mb-2">{option.emoji}</span>
                    <span className="text-sm" style={{ fontWeight: 500 }}>
                      {option.label}
                    </span>
                  </button>
                ))}
              </div>
            </div>
          </div>
        </Card>

        {/* Save Button */}
        <Button
          type="submit"
          className="w-full h-12"
          style={{ backgroundColor: '#4F46E5' }}
        >
          Save Task
        </Button>

        <p className="text-center text-sm mt-4" style={{ color: '#717182' }}>
          No time picker. No complexity. Just add and go.
        </p>
      </form>
    </div>
  );
};
