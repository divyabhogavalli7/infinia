const express = require("express");
const router = express.Router();
const multer = require("multer");
const path = require("path");
const fs = require("fs");
const User = require("../models/User");

// Create uploads folder safely
const uploadPath = path.join(__dirname, "../uploads");

if (!fs.existsSync(uploadPath)) {
  fs.mkdirSync(uploadPath);
}

// Multer storage config
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, uploadPath);
  },
  filename: function (req, file, cb) {
    cb(null, Date.now() + "-" + file.originalname);
  },
});

const upload = multer({ storage: storage });

// Upload route
router.post("/profile-image", upload.single("image"), async (req, res) => {
  try {
    console.log("🔥 UPLOAD API CALLED");
    console.log("BODY:", req.body);
    console.log("FILE:", req.file);

    if (!req.file) {
      return res.status(400).json({ message: "No file uploaded" });
    }

    const { userId } = req.body;

    if (!userId) {
      return res.status(400).json({ message: "UserId missing" });
    }

    const imagePath = "/uploads/" + req.file.filename;

    const user = await User.findByIdAndUpdate(
      userId,
      { profileImage: imagePath },
      { new: true }
    );

    res.json({
      message: "Profile image uploaded successfully",
      profileImage: imagePath,
      user,
    });

  } catch (error) {
    console.log("❌ UPLOAD ERROR:", error);
    res.status(500).json({
      message: "Upload failed",
      error: error.message,
    });
  }
});

module.exports = router;