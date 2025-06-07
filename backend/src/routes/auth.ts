const express = require("express");
import { googleAuth } from "../controllers/authController";

const router = express.Router();

router.post("/google", googleAuth);

module.exports = router;
