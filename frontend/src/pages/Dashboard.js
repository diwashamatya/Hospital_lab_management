import React, { useEffect, useState } from "react";
import { Grid, Paper, Typography, Box, Card, CardContent } from "@mui/material";
import {
  People as PeopleIcon,
  Science as ScienceIcon,
  Assignment as AssignmentIcon,
  Inventory as InventoryIcon,
} from "@mui/icons-material";
import { useAuth } from "../hooks/useAuth";

const Dashboard = () => {
  const { user } = useAuth();
  const [stats, setStats] = useState({
    totalPatients: 0,
    totalOrders: 0,
    pendingOrders: 0,
    completedToday: 0,
  });

  useEffect(() => {
    // Load dashboard stats
    // This would typically come from an API
    setStats({
      totalPatients: 156,
      totalOrders: 1247,
      pendingOrders: 23,
      completedToday: 18,
    });
  }, []);

  const statCards = [
    {
      title: "Total Patients",
      value: stats.totalPatients,
      icon: <PeopleIcon sx={{ fontSize: 40 }} />,
      color: "#2E86AB",
    },
    {
      title: "Total Orders",
      value: stats.totalOrders,
      icon: <AssignmentIcon sx={{ fontSize: 40 }} />,
      color: "#A23B72",
    },
    {
      title: "Pending Orders",
      value: stats.pendingOrders,
      icon: <ScienceIcon sx={{ fontSize: 40 }} />,
      color: "#F18F01",
    },
    {
      title: "Completed Today",
      value: stats.completedToday,
      icon: <InventoryIcon sx={{ fontSize: 40 }} />,
      color: "#06D6A0",
    },
  ];

  return (
    <Box>
      <Typography variant="h4" gutterBottom>
        Welcome back, {user?.first_name}!
      </Typography>

      <Grid container spacing={3}>
        {statCards.map((card, index) => (
          <Grid item xs={12} sm={6} md={3} key={index}>
            <Card>
              <CardContent>
                <Box
                  display="flex"
                  alignItems="center"
                  justifyContent="space-between"
                >
                  <Box>
                    <Typography variant="h6" color="textSecondary" gutterBottom>
                      {card.title}
                    </Typography>
                    <Typography variant="h3" component="div">
                      {card.value}
                    </Typography>
                  </Box>
                  <Box sx={{ color: card.color }}>{card.icon}</Box>
                </Box>
              </CardContent>
            </Card>
          </Grid>
        ))}
      </Grid>

      <Grid container spacing={3} sx={{ mt: 2 }}>
        <Grid item xs={12} md={6}>
          <Paper sx={{ p: 3 }}>
            <Typography variant="h6" gutterBottom>
              Recent Orders
            </Typography>
            <Typography variant="body2" color="textSecondary">
              This section would show recent lab orders with their status.
            </Typography>
          </Paper>
        </Grid>
        <Grid item xs={12} md={6}>
          <Paper sx={{ p: 3 }}>
            <Typography variant="h6" gutterBottom>
              System Alerts
            </Typography>
            <Typography variant="body2" color="textSecondary">
              System notifications and alerts would appear here.
            </Typography>
          </Paper>
        </Grid>
      </Grid>
    </Box>
  );
};

export default Dashboard;
