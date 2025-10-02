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
  Alert,
  CircularProgress,
} from '@mui/material';
import { EmojiEvents as TrophyIcon } from '@mui/icons-material';
import { railsClient } from '../api/railsClient';
import type { LeaderboardEntry } from '../types';

const Leaderboard: React.FC = () => {
  const [entries, setEntries] = useState<LeaderboardEntry[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const fetchLeaderboard = async () => {
      try {
        const data = await railsClient.getGlobalLeaderboard();
        setEntries(data);
      } catch (err) {
        setError('Failed to load leaderboard');
        console.error(err);
      } finally {
        setLoading(false);
      }
    };

    fetchLeaderboard();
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
    <Container maxWidth="md">
      <Box mb={4}>
        <Typography
          variant="h3"
          component="h1"
          gutterBottom
          sx={{ fontSize: { xs: '1.75rem', sm: '2.25rem', md: '3rem' } }}
        >
          <TrophyIcon sx={{ mr: 1, verticalAlign: 'middle', color: 'gold', fontSize: 'inherit' }} />
          Global Leaderboard
        </Typography>
        <Typography variant="body1" color="text.secondary">
          Top performers across all neighborhoods this week
        </Typography>
      </Box>

      <Card>
        <CardContent>
          <TableContainer component={Paper} variant="outlined">
            <Table>
              <TableHead>
                <TableRow>
                  <TableCell>Rank</TableCell>
                  <TableCell>User</TableCell>
                  <TableCell align="right">Score</TableCell>
                </TableRow>
              </TableHead>
              <TableBody>
                {entries.map((entry, index) => (
                  <TableRow
                    key={entry.user_id || entry.id}
                    sx={{
                      backgroundColor:
                        index < 3 ? 'rgba(255, 215, 0, 0.1)' : 'inherit',
                    }}
                  >
                    <TableCell>
                      <Box display="flex" alignItems="center">
                        {index === 0 && (
                          <TrophyIcon sx={{ color: 'gold', fontSize: 24, mr: 1 }} />
                        )}
                        {index === 1 && (
                          <TrophyIcon sx={{ color: 'silver', fontSize: 22, mr: 1 }} />
                        )}
                        {index === 2 && (
                          <TrophyIcon sx={{ color: '#CD7F32', fontSize: 20, mr: 1 }} />
                        )}
                        <Typography variant="body1">{index + 1}</Typography>
                      </Box>
                    </TableCell>
                    <TableCell>
                      <Box display="flex" alignItems="center" gap={2}>
                        <Avatar>{entry.name.charAt(0)}</Avatar>
                        <Box>
                          <Typography variant="body1">{entry.name}</Typography>
                          <Typography variant="caption" color="text.secondary">
                            {entry.email}
                          </Typography>
                        </Box>
                      </Box>
                    </TableCell>
                    <TableCell align="right">
                      <Typography variant="h6" fontWeight="bold">
                        {entry.score}
                      </Typography>
                      <Typography variant="caption" color="text.secondary">
                        points
                      </Typography>
                    </TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
          </TableContainer>

          {entries.length === 0 && (
            <Alert severity="info" sx={{ mt: 2 }}>
              No leaderboard data available yet.
            </Alert>
          )}
        </CardContent>
      </Card>
    </Container>
  );
};

export default Leaderboard;

