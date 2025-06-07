const express = require("express");
import { loginUser, register, googleAuth } from "../controllers/authController";

const router = express.Router();

router.post("/login", loginUser);
router.post("/register", register);
router.post("/google", googleAuth);

export default router;