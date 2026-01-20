const express = require("express");
const router = express.Router();
const { authenticate, authorize } = require("../middleware/auth");

router.get("/profile", authenticate, (req, res) => {
  const user = {
    id: req.user.id,
    email: req.user.email,
    first_name: req.user.first_name,
    last_name: req.user.last_name,
    role: req.user.role_name,
  };
  res.json(user);
});

module.exports = router;
