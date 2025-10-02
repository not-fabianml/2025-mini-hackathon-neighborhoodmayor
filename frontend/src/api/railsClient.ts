import axios, { AxiosInstance } from 'axios';
import type {
  User,
  Neighborhood,
  NeighborhoodDetail,
  LeaderboardEntry,
  Badge,
  LoginCredentials,
  SignupCredentials,
  AuthResponse,
} from '../types';

const BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:3000';

class RailsClient {
  private client: AxiosInstance;

  constructor() {
    this.client = axios.create({
      baseURL: BASE_URL,
      headers: {
        'Content-Type': 'application/json',
      },
    });

    // Request interceptor to add JWT token
    this.client.interceptors.request.use((config) => {
      const token = this.getToken();
      if (token) {
        config.headers.Authorization = `Bearer ${token}`;
      }
      return config;
    });

    // Response interceptor to handle auth errors
    this.client.interceptors.response.use(
      (response) => response,
      (error) => {
        if (error.response?.status === 401) {
          this.clearToken();
          window.location.href = '/login';
        }
        return Promise.reject(error);
      }
    );
  }

  private getToken(): string | null {
    return localStorage.getItem('auth_token');
  }

  private setToken(token: string): void {
    localStorage.setItem('auth_token', token);
  }

  private clearToken(): void {
    localStorage.removeItem('auth_token');
  }

  // Auth endpoints
  async login(credentials: LoginCredentials): Promise<User> {
    const response = await this.client.post<AuthResponse>('/login', {
      user: credentials,
    });

    const token = response.headers.authorization?.replace('Bearer ', '');
    if (token) {
      this.setToken(token);
    }

    return response.data.data;
  }

  async signup(credentials: SignupCredentials): Promise<User> {
    const response = await this.client.post<AuthResponse>('/signup', {
      user: credentials,
    });

    const token = response.headers.authorization?.replace('Bearer ', '');
    if (token) {
      this.setToken(token);
    }

    return response.data.data;
  }

  async logout(): Promise<void> {
    try {
      await this.client.delete('/logout');
    } finally {
      this.clearToken();
    }
  }

  // User endpoints
  async getCurrentUser(): Promise<User> {
    const response = await this.client.get<User>('/api/v1/me');
    return response.data;
  }

  async getUser(id: number): Promise<User> {
    const response = await this.client.get<User>(`/api/v1/users/${id}`);
    return response.data;
  }

  // Neighborhood endpoints
  async getNeighborhoods(): Promise<Neighborhood[]> {
    const response = await this.client.get<Neighborhood[]>('/api/v1/neighborhoods');
    return response.data;
  }

  async getNeighborhood(id: number): Promise<NeighborhoodDetail> {
    const response = await this.client.get<NeighborhoodDetail>(
      `/api/v1/neighborhoods/${id}`
    );
    return response.data;
  }

  async recomputeNeighborhood(id: number): Promise<void> {
    await this.client.post(`/api/v1/neighborhoods/${id}/recompute`);
  }

  // Leaderboard endpoints
  async getGlobalLeaderboard(): Promise<LeaderboardEntry[]> {
    const response = await this.client.get<LeaderboardEntry[]>(
      '/api/v1/leaderboards/global'
    );
    return response.data;
  }

  // Badge endpoints
  async getMyBadges(): Promise<Badge[]> {
    const response = await this.client.get<Badge[]>('/api/v1/badges/mine');
    return response.data;
  }

  async getAllBadges(): Promise<Badge[]> {
    const response = await this.client.get<Badge[]>('/api/v1/badges');
    return response.data;
  }

  // Check if user is authenticated
  isAuthenticated(): boolean {
    return !!this.getToken();
  }
}

export const railsClient = new RailsClient();

