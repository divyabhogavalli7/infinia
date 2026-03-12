const express = require("express");
const router = express.Router();
const Story = require("../models/Story");
const multer = require("multer");

const storage = multer.diskStorage({
  destination: "uploads/",
  filename: (req, file, cb) => {
    cb(null, Date.now() + "-" + file.originalname);
  }
});

const upload = multer({ storage });


/// CREATE STORY
router.post("/create", upload.single("image"), async (req, res) => {

  try {

    const story = new Story({
      user: req.body.userId,
      image: "/uploads/" + req.file.filename
    });

    await story.save();

    res.json(story);

  } catch (err) {

    res.status(500).json({ error: "Failed to create story" });

  }

});


/// GET STORIES
router.get("/", async (req, res) => {

  try {

    const stories = await Story.find()
      .populate("user", "username profileImage")
      .sort({ createdAt: -1 });

    res.json(stories);

  } catch (err) {

    res.status(500).json({ error: "Failed to fetch stories" });

  }

});


/// DELETE STORY
router.delete("/delete/:id", async (req, res) => {

  try {

    await Story.findByIdAndDelete(req.params.id);

    res.json({ message: "Story deleted" });

  } catch (err) {

    res.status(500).json({ error: "Failed to delete story" });

  }

});

module.exports = router;