import React, { useEffect, useState } from 'react';
import {
  Container,
  Typography,
  Box,
  Card,
  CardContent,
  Table,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableRow,
  Paper,
  Avatar,
  Chip,
  Button,
  Alert,
  CircularProgress,
  Grid,
  List,
  ListItem,
  ListItemText,
  Divider,
} from '@mui/material';
import { EmojiEvents as TrophyIcon, Refresh as RefreshIcon } from '@mui/icons-material';
import { useParams } from 'react-router-dom';
import { railsClient } from '../api/railsClient';
import { useAuth } from '../contexts/AuthContext';
import type { NeighborhoodDetail as NeighborhoodDetailType } from '../types';

const NeighborhoodDetail: React.FC = () => {
  const { id } = useParams<{ id: string }>();
  const { user } = useAuth();
  const [neighborhood, setNeighborhood] = useState<NeighborhoodDetailType | null>(null);
  const [loading, setLoading] = useState(true);
  const [recomputing, setRecomputing] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const fetchNeighborhood = async () => {
    if (!id) return;

    try {
      setError(null);
      const data = await railsClient.getNeighborhood(parseInt(id));
      setNeighborhood(data);
    } catch (err) {
      setError('Failed to load neighborhood details');
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchNeighborhood();
  }, [id]);

  const handleRecompute = async () => {
    if (!id || !user?.role || user.role !== 'admin') return;

    setRecomputing(true);
    try {
      await railsClient.recomputeNeighborhood(parseInt(id));
      await fetchNeighborhood();
    } catch (err) {
      setError('Failed to recompute scores');
      console.error(err);
    } finally {
      setRecomputing(false);
    }
  };

  if (loading) {
    return (
      <Container>
        <Box display="flex" justifyContent="center" alignItems="center" minHeight="60vh">
          <CircularProgress />
        </Box>
      </Container>
    );
  }

  if (error || !neighborhood) {
    return (
      <Container>
        <Alert severity="error">{error || 'Neighborhood not found'}</Alert>
      </Container>
    );
  }

  return (
    <Container maxWidth="lg">
      <Box mb={4}>
        <Box display="flex" alignItems="center" gap={2} mb={2}>
          <Typography
            variant="h3"
            component="h1"
            sx={{ fontSize: { xs: '1.75rem', sm: '2.25rem', md: '3rem' } }}
          >
            {neighborhood.emoji} {neighborhood.name}
          </Typography>
          {user?.role === 'admin' && (
            <Button
              variant="outlined"
              startIcon={<RefreshIcon />}
              onClick={handleRecompute}
              disabled={recomputing}
              size="small"
            >
              {recomputing ? 'Recomputing...' : 'Recompute'}
            </Button>
          )}
        </Box>
      </Box>

      <Grid container spacing={3}>
        <Grid item xs={12} md={8}>
          <Card>
            <CardContent>
              <Typography variant="h5" gutterBottom>
                <TrophyIcon sx={{ mr: 1, verticalAlign: 'middle', color: 'gold' }} />
                Leaderboard
              </Typography>
              <TableContainer component={Paper} variant="outlined" sx={{ mt: 2 }}>
                <Table size="small" sx={{ minWidth: { xs: 300, sm: 650 } }}>
                  <TableHead>
                    <TableRow>
                      <TableCell>Rank</TableCell>
                      <TableCell>User</TableCell>
                      <TableCell align="right">Score</TableCell>
                    </TableRow>
                  </TableHead>
                  <TableBody>
                    {neighborhood.leaderboard.map((entry, index) => (
                      <TableRow
                        key={entry.user_id}
                        sx={{
                          backgroundColor:
                            index === 0
                              ? 'rgba(255, 215, 0, 0.1)'
                              : 'inherit',
                        }}
                      >
                        <TableCell>
                          <Box display="flex" alignItems="center">
                            {index === 0 && (
                              <TrophyIcon
                                sx={{ color: 'gold', fontSize: 20, mr: 1 }}
                              />
                            )}
                            {index + 1}
                          </Box>
                        </TableCell>
                        <TableCell>
                          <Box display="flex" alignItems="center" gap={1}>
                            <Avatar sx={{ width: 32, height: 32 }}>
                              {entry.name.charAt(0)}
                            </Avatar>
                            <Box>
                              <Typography variant="body2">{entry.name}</Typography>
                              {index === 0 && (
                                <Chip
                                  label="Mayor"
                                  size="small"
                                  color="warning"
                                  sx={{ height: 20 }}
                                />
                              )}
                            </Box>
                          </Box>
                        </TableCell>
                        <TableCell align="right">
                          <Typography variant="body2" fontWeight="bold">
                            {entry.score} pts
                          </Typography>
                        </TableCell>
                      </TableRow>
                    ))}
                  </TableBody>
                </Table>
              </TableContainer>
            </CardContent>
          </Card>
        </Grid>

        <Grid item xs={12} md={4}>
          <Card>
            <CardContent>
              <Typography variant="h6" gutterBottom>
                Recent Activity
              </Typography>
              <List dense>
                {neighborhood.recent_score_events.slice(0, 10).map((event) => (
                  <React.Fragment key={event.id}>
                    <ListItem>
                      <ListItemText
                        primary={
                          <Typography variant="body2">
                            {event.user_name || `User ${event.user_id}`}
                          </Typography>
                        }
                        secondary={
                          <Box>
                            <Typography variant="caption" color="text.secondary">
                              {event.points} points
                            </Typography>
                            <Typography variant="caption" display="block" color="text.secondary">
                              {new Date(event.occurred_at).toLocaleDateString()}
                            </Typography>
                          </Box>
                        }
                      />
                    </ListItem>
                    <Divider component="li" />
                  </React.Fragment>
                ))}
              </List>
              {neighborhood.recent_score_events.length === 0 && (
                <Typography variant="body2" color="text.secondary" align="center" sx={{ py: 2 }}>
                  No recent activity
                </Typography>
              )}
            </CardContent>
          </Card>
        </Grid>
      </Grid>
    </Container>
  );
};

export default NeighborhoodDetail;

