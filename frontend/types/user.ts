export interface User {
  id: string;
  email: string;
  username: string;
  about: string | null;
  language: string | null;
  profile_photo?: string | null;
  last_seen?: string | null;
}

export interface AuthResponse {
  access_token: string;
  refresh_token: string;
  expires_in: number;
  user: User;
}
