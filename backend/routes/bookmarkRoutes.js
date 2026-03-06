const express = require("express");
const router = express.Router();
const Bookmark = require("../models/Bookmark");


// ================= SAVE BOOKMARK =================

router.post("/save", async (req, res) => {
  try {

    const { userId, postId } = req.body;

    const existing = await Bookmark.findOne({
      user: userId,
      post: postId,
    });

    if (existing) {
      await Bookmark.deleteOne({ _id: existing._id });

      return res.json({
        message: "Bookmark removed",
      });
    }

    const bookmark = new Bookmark({
      user: userId,
      post: postId,
    });

    await bookmark.save();

    res.json({
      message: "Post saved",
    });

  } catch (err) {
    res.status(500).json(err);
  }
});


// ================= GET USER BOOKMARKS =================

router.get("/:userId", async (req, res) => {
  try {

    const bookmarks = await Bookmark.find({
      user: req.params.userId,
    }).populate("post");

    res.json(bookmarks);

  } catch (err) {
    res.status(500).json(err);
  }
});

module.exports = router;