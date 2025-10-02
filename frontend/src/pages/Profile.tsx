import React, { useEffect, useState } from 'react';
import {
  Container,
  Typography,
  Box,
  Card,
  CardContent,
  Avatar,
  Grid,
  Chip,
  Alert,
  CircularProgress,
} from '@mui/material';
import { useAuth } from '../contexts/AuthContext';
import { railsClient } from '../api/railsClient';
import type { Badge } from '../types';

const Profile: React.FC = () => {
  const { user } = useAuth();
  const [badges, setBadges] = useState<Badge[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const fetchBadges = async () => {
      try {
        const data = await railsClient.getMyBadges();
        setBadges(data);
      } catch (err) {
        setError('Failed to load badges');
        console.error(err);
      } finally {
        setLoading(false);
      }
    };

    fetchBadges();
  }, []);

  if (!user) {
    return (
      <Container>
        <Alert severity="error">Please log in to view your profile</Alert>
      </Container>
    );
  }

  return (
    <Container maxWidth="md">
      <Box mb={4}>
        <Typography
          variant="h3"
          component="h1"
          gutterBottom
          sx={{ fontSize: { xs: '1.75rem', sm: '2.25rem', md: '3rem' } }}
        >
          My Profile
        </Typography>
      </Box>

      <Card sx={{ mb: 3 }}>
        <CardContent>
          <Box display="flex" alignItems="center" gap={2} flexWrap="wrap">
            <Avatar
              sx={{
                width: { xs: 64, sm: 80 },
                height: { xs: 64, sm: 80 },
                bgcolor: 'primary.main',
                fontSize: { xs: '2rem', sm: '2.5rem' },
              }}
            >
              {user.display_name.charAt(0).toUpperCase()}
            </Avatar>
            <Box>
              <Typography variant="h5">{user.display_name}</Typography>
              <Typography variant="body2" color="text.secondary">
                {user.email}
              </Typography>
              <Chip
                label={user.role === 'admin' ? 'Admin' : 'User'}
                size="small"
                color={user.role === 'admin' ? 'secondary' : 'default'}
                sx={{ mt: 1 }}
              />
            </Box>
          </Box>

          <Box mt={3}>
            <Typography variant="h6" gutterBottom>
              Weekly Score
            </Typography>
            <Typography variant="h4" color="primary">
              {user.weekly_score} points
            </Typography>
          </Box>
        </CardContent>
      </Card>

      <Card>
        <CardContent>
          <Typography variant="h6" gutterBottom>
            Badges Earned
          </Typography>

          {loading ? (
            <Box display="flex" justifyContent="center" py={4}>
              <CircularProgress />
            </Box>
          ) : error ? (
            <Alert severity="error">{error}</Alert>
          ) : badges.length > 0 ? (
            <Grid container spacing={2} sx={{ mt: 1 }}>
              {badges.map((badge) => (
                <Grid item xs={12} sm={6} key={badge.id}>
                  <Card variant="outlined">
                    <CardContent>
                      <Box display="flex" alignItems="center" gap={2}>
                        <Typography variant="h3">{badge.icon}</Typography>
                        <Box>
                          <Typography variant="subtitle1" fontWeight="bold">
                            {badge.name}
                          </Typography>
                          <Typography variant="body2" color="text.secondary">
                            {badge.description}
                          </Typography>
                          {badge.awarded_at && (
                            <Typography variant="caption" color="text.secondary">
                              Earned on {new Date(badge.awarded_at).toLocaleDateString()}
                            </Typography>
                          )}
                        </Box>
                      </Box>
                    </CardContent>
                  </Card>
                </Grid>
              ))}
            </Grid>
          ) : (
            <Alert severity="info">
              No badges earned yet. Keep booking spaces to earn badges!
            </Alert>
          )}
        </CardContent>
      </Card>
    </Container>
  );
};

export default Profile;

