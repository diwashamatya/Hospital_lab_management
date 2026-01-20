const Joi = require("joi");

// Common validation schemas
const schemas = {
  // User schemas
  login: Joi.object({
    email: Joi.string().email().required(),
    password: Joi.string().min(6).required(),
  }),

  register: Joi.object({
    email: Joi.string().email().required(),
    password: Joi.string().min(6).required(),
    first_name: Joi.string().min(2).required(),
    last_name: Joi.string().min(2).required(),
    role_id: Joi.number().integer().required(),
  }),

  // Patient schemas
  patient: Joi.object({
    mrn: Joi.string().optional(),
    first_name: Joi.string().min(2).required(),
    last_name: Joi.string().min(2).required(),
    date_of_birth: Joi.date().required(),
    gender: Joi.string().valid("Male", "Female", "Other").required(),
    phone: Joi.string().optional(),
    email: Joi.string().email().optional(),
    address: Joi.string().optional(),
    emergency_contact_name: Joi.string().optional(),
    emergency_contact_phone: Joi.string().optional(),
    insurance_provider: Joi.string().optional(),
    insurance_number: Joi.string().optional(),
  }),

  // Order schemas
  order: Joi.object({
    patient_id: Joi.number().integer().required(),
    priority: Joi.string()
      .valid("Routine", "Urgent", "STAT")
      .default("Routine"),
    notes: Joi.string().optional(),
    tests: Joi.array().items(Joi.number().integer()).min(1).required(),
  }),

  // Sample schemas
  sample: Joi.object({
    barcode: Joi.string().required(),
    order_id: Joi.number().integer().required(),
    test_id: Joi.number().integer().required(),
    specimen_type: Joi.string().required(),
    volume: Joi.string().optional(),
    collection_date: Joi.date().optional(),
    collection_time: Joi.string().optional(),
    storage_location: Joi.string().optional(),
    notes: Joi.string().optional(),
  }),

  // Result schemas
  result: Joi.object({
    sample_id: Joi.number().integer().required(),
    parameter_name: Joi.string().required(),
    value: Joi.string().required(),
    unit: Joi.string().optional(),
    reference_range: Joi.string().optional(),
    instrument_id: Joi.string().optional(),
    notes: Joi.string().optional(),
  }),
};

const validate = (schemaName) => {
  return (req, res, next) => {
    const schema = schemas[schemaName];
    if (!schema) {
      return res.status(500).json({ error: "Validation schema not found" });
    }

    const { error, value } = schema.validate(req.body, {
      abortEarly: false,
      stripUnknown: true,
    });

    if (error) {
      return res.status(400).json({
        error: "Validation failed",
        details: error.details.map((detail) => ({
          field: detail.path.join("."),
          message: detail.message,
        })),
      });
    }

    req.body = value;
    next();
  };
};

module.exports = { validate };
