const express = require("express");
const router = express.Router();
const { authenticate } = require("../middleware/auth");
const { getConnection } = require("../config/database");

router.get("/", authenticate, async (req, res) => {
  try {
    const connection = getConnection();
    const [tests] = await connection.execute(
      "SELECT * FROM test_catalog WHERE is_active = true ORDER BY name",
    );
    res.json(tests);
  } catch (error) {
    res.status(500).json({ error: "Failed to fetch tests" });
  }
});

module.exports = router;
