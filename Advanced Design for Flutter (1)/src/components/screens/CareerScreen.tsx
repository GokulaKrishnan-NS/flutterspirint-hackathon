import React, { useState } from 'react';
import { Trophy, Flame, Star, CheckCircle2, Circle } from 'lucide-react';
import { Card } from '../ui/card';
import { Badge } from '../ui/badge';
import { Button } from '../ui/button';
import { Progress } from '../ui/progress';
import { CareerStep, Achievement, UserProfile } from '../../types';

interface CareerScreenProps {
  userProfile: UserProfile;
  careerSteps: CareerStep[];
  achievements: Achievement[];
  onToggleChecklistItem: (stepId: string, itemId: string) => void;
}

export const CareerScreen: React.FC<CareerScreenProps> = ({
  userProfile,
  careerSteps,
  achievements,
  onToggleChecklistItem,
}) => {
  const [expandedStep, setExpandedStep] = useState<string | null>(null);

  const levelColors = {
    beginner: { bg: '#D1FAE5', text: '#065F46', border: '#10B981' },
    intermediate: { bg: '#FEF3C7', text: '#92400E', border: '#F59E0B' },
    advanced: { bg: '#E0E7FF', text: '#3730A3', border: '#4F46E5' },
  };

  const calculateProgress = (step: CareerStep) => {
    const total = step.checklist.length;
    const completed = step.checklist.filter(item => item.completed).length;
    return total > 0 ? (completed / total) * 100 : 0;
  };

  const overallProgress = careerSteps.length > 0
    ? careerSteps.reduce((acc, step) => acc + calculateProgress(step), 0) / careerSteps.length
    : 0;

  const unlockedAchievements = achievements.filter(a => a.unlockedAt);

  return (
    <div className="pb-20 px-4 pt-6 max-w-screen-lg mx-auto">
      {/* Header */}
      <div className="mb-6">
        <h1 className="mb-1">Career Focus</h1>
        <p style={{ color: '#717182' }}>Your path to {userProfile.careerGoal || 'success'}</p>
      </div>

      {/* Gamification Stats */}
      <Card className="p-6 mb-6 shadow-sm" style={{ background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)' }}>
        <div className="grid grid-cols-3 gap-4 text-white">
          <div className="text-center">
            <div className="flex items-center justify-center mb-2">
              <Flame size={28} />
            </div>
            <div className="text-2xl mb-1" style={{ fontWeight: 600 }}>
              {userProfile.streak}
            </div>
            <div className="text-xs opacity-90">Day Streak</div>
          </div>
          <div className="text-center">
            <div className="flex items-center justify-center mb-2">
              <Star size={28} />
            </div>
            <div className="text-2xl mb-1" style={{ fontWeight: 600 }}>
              {userProfile.points}
            </div>
            <div className="text-xs opacity-90">Points</div>
          </div>
          <div className="text-center">
            <div className="flex items-center justify-center mb-2">
              <Trophy size={28} />
            </div>
            <div className="text-2xl mb-1" style={{ fontWeight: 600 }}>
              {unlockedAchievements.length}
            </div>
            <div className="text-xs opacity-90">Achievements</div>
          </div>
        </div>
      </Card>

      {/* Overall Progress */}
      <Card className="p-6 mb-6 shadow-sm">
        <div className="mb-3">
          <div className="flex items-center justify-between mb-2">
            <h3>Overall Progress</h3>
            <span style={{ fontWeight: 600, color: '#4F46E5' }}>
              {Math.round(overallProgress)}%
            </span>
          </div>
          <Progress value={overallProgress} className="h-3" />
        </div>
        <p className="text-sm" style={{ color: '#717182' }}>
          Keep going! Every small step counts towards your goal.
        </p>
      </Card>

      {/* Career Roadmap */}
      <div className="mb-6">
        <h3 className="mb-4">Career Roadmap</h3>
        <div className="space-y-4">
          {careerSteps.map((step, index) => {
            const isExpanded = expandedStep === step.id;
            const progress = calculateProgress(step);
            const colors = levelColors[step.level];

            return (
              <Card
                key={step.id}
                className="overflow-hidden shadow-sm"
                style={{ borderLeft: `4px solid ${colors.border}` }}
              >
                <button
                  onClick={() => setExpandedStep(isExpanded ? null : step.id)}
                  className="w-full p-4 text-left transition-colors hover:bg-gray-50"
                >
                  <div className="flex items-start justify-between mb-3">
                    <div className="flex-1">
                      <div className="flex items-center gap-2 mb-2">
                        <Badge
                          style={{
                            backgroundColor: colors.bg,
                            color: colors.text,
                          }}
                        >
                          {step.level}
                        </Badge>
                        {step.completed && (
                          <CheckCircle2 size={20} className="text-green-600" />
                        )}
                      </div>
                      <h4 className="mb-1">{step.title}</h4>
                      <p className="text-sm" style={{ color: '#717182' }}>
                        {step.description}
                      </p>
                    </div>
                    <div className="text-sm text-right ml-4" style={{ color: '#717182' }}>
                      {step.estimatedTime}
                    </div>
                  </div>
                  <Progress value={progress} className="h-2" />
                  <div className="text-xs mt-2" style={{ color: '#717182' }}>
                    {step.checklist.filter(item => item.completed).length} of{' '}
                    {step.checklist.length} completed
                  </div>
                </button>

                {isExpanded && (
                  <div className="px-4 pb-4 pt-2 border-t">
                    <div className="space-y-2">
                      {step.checklist.map((item) => (
                        <button
                          key={item.id}
                          onClick={() => onToggleChecklistItem(step.id, item.id)}
                          className="flex items-center gap-3 w-full p-3 rounded-lg hover:bg-gray-50 transition-colors text-left"
                        >
                          {item.completed ? (
                            <CheckCircle2 size={20} className="text-green-600 flex-shrink-0" />
                          ) : (
                            <Circle size={20} className="text-gray-400 flex-shrink-0" />
                          )}
                          <span
                            className={item.completed ? 'line-through' : ''}
                            style={{ color: item.completed ? '#9CA3AF' : undefined }}
                          >
                            {item.task}
                          </span>
                        </button>
                      ))}
                    </div>
                  </div>
                )}
              </Card>
            );
          })}
        </div>
      </div>

      {/* Achievements */}
      <div>
        <h3 className="mb-4">Achievements</h3>
        <div className="grid grid-cols-2 gap-3">
          {achievements.map((achievement) => {
            const isUnlocked = !!achievement.unlockedAt;
            return (
              <Card
                key={achievement.id}
                className="p-4 text-center shadow-sm"
                style={{
                  opacity: isUnlocked ? 1 : 0.5,
                  backgroundColor: isUnlocked ? '#F0F9FF' : undefined,
                }}
              >
                <div className="text-4xl mb-2">{achievement.icon}</div>
                <h4 className="mb-1 text-sm">{achievement.title}</h4>
                <p className="text-xs" style={{ color: '#717182' }}>
                  {achievement.description}
                </p>
                {isUnlocked && (
                  <Badge className="mt-2" variant="outline" style={{ backgroundColor: '#D1FAE5', color: '#065F46', borderColor: '#10B981' }}>
                    Unlocked
                  </Badge>
                )}
              </Card>
            );
          })}
        </div>
      </div>

      {/* Daily Tip */}
      <Card className="p-4 mt-6 shadow-sm" style={{ backgroundColor: '#FEF3C7' }}>
        <div className="flex items-start gap-3">
          <div className="text-2xl">📌</div>
          <div className="flex-1">
            <h4 className="mb-1">Today's Micro-Tip</h4>
            <p className="text-sm" style={{ color: '#717182' }}>
              Spend 15 minutes learning one new command or technique today. 
              Small daily progress leads to mastery.
            </p>
          </div>
        </div>
      </Card>
    </div>
  );
};
