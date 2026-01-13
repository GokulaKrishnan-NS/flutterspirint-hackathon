import React, { useState } from 'react';
import { ArrowRight } from 'lucide-react';
import { Card } from '../ui/card';
import { Button } from '../ui/button';
import { Input } from '../ui/input';
import { Label } from '../ui/label';
import { Stream, CareerGoal } from '../../types';

interface OnboardingScreenProps {
  onComplete: (name: string, stream: Stream, careerGoal: CareerGoal) => void;
}

export const OnboardingScreen: React.FC<OnboardingScreenProps> = ({ onComplete }) => {
  const [step, setStep] = useState(1);
  const [name, setName] = useState('');
  const [selectedStream, setSelectedStream] = useState<Stream | null>(null);
  const [selectedCareer, setSelectedCareer] = useState<CareerGoal | null>(null);

  const streams: { value: Stream; label: string; emoji: string }[] = [
    { value: 'CSE', label: 'Computer Science', emoji: '💻' },
    { value: 'IT', label: 'Information Technology', emoji: '🌐' },
    { value: 'ECE', label: 'Electronics & Communication', emoji: '⚡' },
    { value: 'MECH', label: 'Mechanical Engineering', emoji: '⚙️' },
    { value: 'CIVIL', label: 'Civil Engineering', emoji: '🏗️' },
    { value: 'OTHER', label: 'Other', emoji: '🎓' },
  ];

  const careers: { value: CareerGoal; label: string; emoji: string }[] = [
    { value: 'Penetration Tester', label: 'Penetration Tester', emoji: '🔒' },
    { value: 'Software Developer', label: 'Software Developer', emoji: '👨‍💻' },
    { value: 'Data Scientist', label: 'Data Scientist', emoji: '📊' },
    { value: 'Cloud Architect', label: 'Cloud Architect', emoji: '☁️' },
    { value: 'DevOps Engineer', label: 'DevOps Engineer', emoji: '🔧' },
    { value: 'ML Engineer', label: 'ML Engineer', emoji: '🤖' },
  ];

  const handleNext = () => {
    if (step === 1 && name && selectedStream) {
      setStep(2);
    } else if (step === 2 && selectedCareer && selectedStream && name) {
      onComplete(name, selectedStream, selectedCareer);
    }
  };

  if (step === 1) {
    return (
      <div className="min-h-screen flex flex-col items-center justify-center px-4 bg-gradient-to-br from-indigo-50 to-purple-50">
        <div className="max-w-2xl w-full">
          {/* Hero */}
          <div className="text-center mb-8">
            <div className="text-6xl mb-4">🎯</div>
            <h1 className="mb-3">Welcome to Mental Load Manager</h1>
            <p className="text-lg" style={{ color: '#717182' }}>
              Let's personalize your experience
            </p>
          </div>

          {/* Name and Stream Selection */}
          <Card className="p-6 shadow-lg mb-6">
            <div className="mb-6">
              <Label htmlFor="name">What's your name?</Label>
              <Input
                id="name"
                value={name}
                onChange={(e) => setName(e.target.value)}
                placeholder="Enter your name"
                className="mt-2"
                autoFocus
              />
            </div>

            <h3 className="mb-4">Select Your Stream</h3>
            <div className="grid grid-cols-2 gap-3">
              {streams.map((stream) => (
                <button
                  key={stream.value}
                  onClick={() => setSelectedStream(stream.value)}
                  className="flex items-center gap-3 p-4 rounded-lg border-2 transition-all hover:scale-105"
                  style={{
                    borderColor: selectedStream === stream.value ? '#4F46E5' : '#E5E7EB',
                    backgroundColor: selectedStream === stream.value ? '#EEF2FF' : 'white',
                  }}
                >
                  <span className="text-3xl">{stream.emoji}</span>
                  <span style={{ fontWeight: selectedStream === stream.value ? 600 : 400 }}>
                    {stream.label}
                  </span>
                </button>
              ))}
            </div>
          </Card>

          <Button
            onClick={handleNext}
            disabled={!selectedStream || !name}
            className="w-full h-12"
            style={{ backgroundColor: '#4F46E5' }}
          >
            Continue
            <ArrowRight size={20} className="ml-2" />
          </Button>

          <p className="text-center text-sm mt-4" style={{ color: '#9CA3AF' }}>
            Step 1 of 2
          </p>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen flex flex-col items-center justify-center px-4 bg-gradient-to-br from-indigo-50 to-purple-50">
      <div className="max-w-2xl w-full">
        {/* Hero */}
        <div className="text-center mb-8">
          <div className="text-6xl mb-4">🚀</div>
          <h1 className="mb-3">What's Your Career Goal?</h1>
          <p className="text-lg" style={{ color: '#717182' }}>
            We'll create a personalized roadmap for you
          </p>
        </div>

        {/* Career Selection */}
        <Card className="p-6 shadow-lg mb-6">
          <h3 className="mb-4">Choose Your Path</h3>
          <div className="grid grid-cols-2 gap-3">
            {careers.map((career) => (
              <button
                key={career.value}
                onClick={() => setSelectedCareer(career.value)}
                className="flex items-center gap-3 p-4 rounded-lg border-2 transition-all hover:scale-105"
                style={{
                  borderColor: selectedCareer === career.value ? '#4F46E5' : '#E5E7EB',
                  backgroundColor: selectedCareer === career.value ? '#EEF2FF' : 'white',
                }}
              >
                <span className="text-3xl">{career.emoji}</span>
                <span
                  className="text-sm text-left"
                  style={{ fontWeight: selectedCareer === career.value ? 600 : 400 }}
                >
                  {career.label}
                </span>
              </button>
            ))}
          </div>
        </Card>

        <div className="flex gap-3">
          <Button
            onClick={() => setStep(1)}
            variant="outline"
            className="flex-1 h-12"
          >
            Back
          </Button>
          <Button
            onClick={handleNext}
            disabled={!selectedCareer}
            className="flex-1 h-12"
            style={{ backgroundColor: '#4F46E5' }}
          >
            Get Started
            <ArrowRight size={20} className="ml-2" />
          </Button>
        </div>

        <p className="text-center text-sm mt-4" style={{ color: '#9CA3AF' }}>
          Step 2 of 2 • You can skip login entirely
        </p>
      </div>
    </div>
  );
};