import React from 'react';
import { Home, Calendar, ListTodo, Lightbulb, Target } from 'lucide-react';

export type NavScreen = 'home' | 'calendar' | 'tasks' | 'insights' | 'career';

interface BottomNavProps {
  currentScreen: NavScreen;
  onNavigate: (screen: NavScreen) => void;
}

export const BottomNav: React.FC<BottomNavProps> = ({ currentScreen, onNavigate }) => {
  const navItems = [
    { id: 'home' as NavScreen, icon: Home, label: 'Home' },
    { id: 'calendar' as NavScreen, icon: Calendar, label: 'Calendar' },
    { id: 'tasks' as NavScreen, icon: ListTodo, label: 'Tasks' },
    { id: 'insights' as NavScreen, icon: Lightbulb, label: 'Insights' },
    { id: 'career' as NavScreen, icon: Target, label: 'Career' },
  ];

  return (
    <nav className="fixed bottom-0 left-0 right-0 bg-white border-t border-border z-50">
      <div className="max-w-screen-lg mx-auto flex justify-around items-center h-16 px-2">
        {navItems.map((item) => {
          const Icon = item.icon;
          const isActive = currentScreen === item.id;
          
          return (
            <button
              key={item.id}
              onClick={() => onNavigate(item.id)}
              className="flex flex-col items-center justify-center flex-1 h-full transition-colors"
              style={{ color: isActive ? '#4F46E5' : '#717182' }}
            >
              <Icon size={24} strokeWidth={isActive ? 2.5 : 2} />
              <span className="text-xs mt-1">{item.label}</span>
            </button>
          );
        })}
      </div>
    </nav>
  );
};
