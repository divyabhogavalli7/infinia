const express = require("express");
const router = express.Router();
const multer = require("multer");
const Story = require("../models/Story");

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, "uploads/");
  },
  filename: (req, file, cb) => {
    cb(null, Date.now() + "-" + file.originalname);
  },
});

const upload = multer({ storage });

// CREATE STORY
router.post("/create", upload.single("image"), async (req, res) => {
  try {

    const story = new Story({
      user: req.body.userId,
      image: "/uploads/" + req.file.filename,
    });

    await story.save();

    res.json(story);

  } catch (err) {
    res.status(500).json(err);
  }
});

// GET STORIES
router.get("/", async (req, res) => {

  const stories = await Story.find()
    .populate("user", "username profileImage")
    .sort({ createdAt: -1 });

  res.json(stories);

});

module.exports = router;