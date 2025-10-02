import React, { useEffect, useState } from 'react';
import {
  Container,
  Typography,
  Grid,
  Card,
  CardContent,
  CardHeader,
  Avatar,
  Box,
  Chip,
  LinearProgress,
  Alert,
  CircularProgress,
} from '@mui/material';
import { EmojiEvents as TrophyIcon } from '@mui/icons-material';
import { useNavigate } from 'react-router-dom';
import { railsClient } from '../api/railsClient';
import type { Neighborhood } from '../types';

const Home: React.FC = () => {
  const [neighborhoods, setNeighborhoods] = useState<Neighborhood[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const navigate = useNavigate();

  useEffect(() => {
    const fetchNeighborhoods = async () => {
      try {
        const data = await railsClient.getNeighborhoods();
        setNeighborhoods(data);
      } catch (err) {
        setError('Failed to load neighborhoods');
        console.error(err);
      } finally {
        setLoading(false);
      }
    };

    fetchNeighborhoods();
  }, []);

  if (loading) {
    return (
      <Container>
        <Box display="flex" justifyContent="center" alignItems="center" minHeight="60vh">
          <CircularProgress />
        </Box>
      </Container>
    );
  }

  if (error) {
    return (
      <Container>
        <Alert severity="error">{error}</Alert>
      </Container>
    );
  }

  return (
    <Container maxWidth="lg">
      <Box mb={4}>
        <Typography
          variant="h3"
          component="h1"
          gutterBottom
          sx={{
            fontSize: { xs: '1.75rem', sm: '2.25rem', md: '3rem' },
          }}
        >
          Neighborhood Mayors 🏆
        </Typography>
        <Typography variant="body1" color="text.secondary">
          Compete for the mayor title in your favorite neighborhood!
        </Typography>
      </Box>

      <Grid container spacing={{ xs: 2, md: 3 }}>
        {neighborhoods.map((neighborhood) => (
          <Grid item xs={12} sm={6} md={4} key={neighborhood.id}>
            <Card
              sx={{
                cursor: 'pointer',
                transition: 'transform 0.2s, box-shadow 0.2s',
                '&:hover': {
                  transform: 'translateY(-4px)',
                  boxShadow: 6,
                },
              }}
              onClick={() => navigate(`/neighborhood/${neighborhood.id}`)}
            >
              <CardHeader
                avatar={
                  <Avatar
                    sx={{
                      bgcolor: neighborhood.color || '#1976d2',
                      fontSize: '2rem',
                    }}
                  >
                    {neighborhood.emoji}
                  </Avatar>
                }
                title={neighborhood.name}
                subheader={
                  neighborhood.current_mayor ? (
                    <Box display="flex" alignItems="center" gap={0.5} mt={0.5}>
                      <TrophyIcon sx={{ fontSize: 16, color: 'gold' }} />
                      <Typography variant="caption">
                        {neighborhood.current_mayor.display_name}
                      </Typography>
                    </Box>
                  ) : (
                    <Typography variant="caption" color="text.secondary">
                      No mayor yet
                    </Typography>
                  )
                }
              />
              <CardContent>
                <Box mb={2}>
                  <Box display="flex" justifyContent="space-between" mb={1}>
                    <Typography variant="body2" color="text.secondary">
                      Your Score
                    </Typography>
                    <Typography variant="body2" fontWeight="bold">
                      {neighborhood.weekly_totals.my_score} pts
                    </Typography>
                  </Box>
                  <LinearProgress
                    variant="determinate"
                    value={
                      neighborhood.weekly_totals.top_score > 0
                        ? (neighborhood.weekly_totals.my_score /
                            neighborhood.weekly_totals.top_score) *
                          100
                        : 0
                    }
                    sx={{ height: 8, borderRadius: 4 }}
                  />
                </Box>

                <Box display="flex" gap={1} flexWrap="wrap">
                  <Chip
                    size="small"
                    label={`Top: ${neighborhood.weekly_totals.top_score} pts`}
                    color="primary"
                    variant="outlined"
                  />
                  <Chip
                    size="small"
                    label={`Total: ${neighborhood.weekly_totals.total} pts`}
                    variant="outlined"
                  />
                </Box>
              </CardContent>
            </Card>
          </Grid>
        ))}
      </Grid>

      {neighborhoods.length === 0 && (
        <Alert severity="info">No neighborhoods available yet.</Alert>
      )}
    </Container>
  );
};

export default Home;

