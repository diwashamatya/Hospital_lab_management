const express = require("express");
const router = express.Router();
const { authenticate, authorize } = require("../middleware/auth");
const { validate } = require("../middleware/validation");
const { getConnection } = require("../config/database");
const logger = require("../utils/logger");

// Get all patients
router.get("/", authenticate, async (req, res) => {
  try {
    const { search = "", page = 1, limit = 20 } = req.query;
    const offset = (page - 1) * limit;
    const connection = getConnection();

    let whereClause = "WHERE 1=1";
    let params = [];

    if (search) {
      whereClause +=
        " AND (first_name LIKE ? OR last_name LIKE ? OR mrn LIKE ?)";
      const searchTerm = `%${search}%`;
      params.push(searchTerm, searchTerm, searchTerm);
    }

    const [patients] = await connection.execute(
      `SELECT id, mrn, first_name, last_name, date_of_birth, gender, phone, email, created_at 
       FROM patients 
       ${whereClause} 
       ORDER BY created_at DESC 
       LIMIT ? OFFSET ?`,
      [...params, parseInt(limit), parseInt(offset)],
    );

    res.json(patients);
  } catch (error) {
    logger.error("Get patients error:", error);
    res.status(500).json({ error: "Failed to fetch patients" });
  }
});

// Get patient by ID
router.get("/:id", authenticate, async (req, res) => {
  try {
    const connection = getConnection();
    const [patients] = await connection.execute(
      "SELECT * FROM patients WHERE id = ?",
      [req.params.id],
    );

    if (patients.length === 0) {
      return res.status(404).json({ error: "Patient not found" });
    }

    res.json(patients[0]);
  } catch (error) {
    logger.error("Get patient error:", error);
    res.status(500).json({ error: "Failed to fetch patient" });
  }
});

// Create new patient
router.post(
  "/",
  authenticate,
  authorize("Super Admin", "Lab Director", "Data Entry Clerk"),
  validate("patient"),
  async (req, res) => {
    try {
      const connection = getConnection();

      let mrn = req.body.mrn;
      if (!mrn) {
        const [mrnResult] = await connection.execute(
          "SELECT COUNT(*) + 1 as next_mrn FROM patients",
        );
        mrn = `MRN${String(mrnResult[0].next_mrn).padStart(6, "0")}`;
      }

      const [result] = await connection.execute(
        `INSERT INTO patients (mrn, first_name, last_name, date_of_birth, gender, phone, email, address) 
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          mrn,
          req.body.first_name,
          req.body.last_name,
          req.body.date_of_birth,
          req.body.gender,
          req.body.phone,
          req.body.email,
          req.body.address,
        ],
      );

      const [newPatient] = await connection.execute(
        "SELECT * FROM patients WHERE id = ?",
        [result.insertId],
      );

      logger.info(`New patient created: ${mrn} by user ${req.user.email}`);
      res.status(201).json(newPatient[0]);
    } catch (error) {
      logger.error("Create patient error:", error);
      res.status(500).json({ error: "Failed to create patient" });
    }
  },
);

module.exports = router;
