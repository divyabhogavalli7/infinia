const express = require("express");
const router = express.Router();
const User = require("../models/User");
const Post = require("../models/Post");

/// SAVE / REMOVE BOOKMARK
router.post("/bookmark/:postId", async (req, res) => {

  try {

    const { userId } = req.body;
    const postId = req.params.postId;

    const user = await User.findById(userId);

    if (!user) {
      return res.status(404).json({ message: "User not found" });
    }

    // toggle bookmark
    if (user.bookmarks.includes(postId)) {

      user.bookmarks = user.bookmarks.filter(
        id => id.toString() !== postId
      );

      await user.save();

      return res.json({ message: "Bookmark removed" });

    }

    user.bookmarks.push(postId);

    await user.save();

    res.json({ message: "Post bookmarked" });

  } catch (error) {

    console.log(error);
    res.status(500).json({ message: "Server error" });

  }

});


/// GET BOOKMARKED POSTS
router.get("/saved/:userId", async (req, res) => {

  try {

    const user = await User.findById(req.params.userId)
      .populate("bookmarks");

    if (!user) {
      return res.status(404).json({ message: "User not found" });
    }

    res.json(user.bookmarks);

  } catch (error) {

    console.log(error);
    res.status(500).json({ message: "Server error" });

  }

});

module.exports = router;