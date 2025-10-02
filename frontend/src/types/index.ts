// User types
export interface User {
  id: number;
  email: string;
  display_name: string;
  role: 'user' | 'admin';
  huddle_employee_id?: string;
  weekly_score: number;
}

// Neighborhood types
export interface Neighborhood {
  id: number;
  name: string;
  emoji: string;
  color: string;
  is_active: boolean;
  current_mayor?: {
    id: number;
    display_name: string;
    score: number;
  };
  weekly_totals: {
    my_score: number;
    top_score: number;
    total: number;
  };
}

export interface NeighborhoodDetail {
  id: number;
  name: string;
  emoji: string;
  color: string;
  leaderboard: LeaderboardEntry[];
  recent_score_events: ScoreEvent[];
}

// Leaderboard types
export interface LeaderboardEntry {
  user_id: number;
  name: string;
  email?: string;
  score: number;
}

// Score Event types
export interface ScoreEvent {
  id: number;
  user_id: number;
  neighborhood_id: number;
  points: number;
  source: string;
  occurred_at: string;
  user_name?: string;
}

// Badge types
export interface Badge {
  id: number;
  code: string;
  name: string;
  description: string;
  icon: string;
  awarded_at?: string;
}

// Auth types
export interface LoginCredentials {
  email: string;
  password: string;
}

export interface SignupCredentials {
  email: string;
  password: string;
  password_confirmation: string;
  display_name: string;
}

export interface AuthResponse {
  message: string;
  data: User;
}

export interface AuthError {
  message: string;
  errors?: string[];
}

