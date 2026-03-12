const Comment = require("../models/Comment");
const Post = require("../models/Post");
const Notification = require("../models/Notification");

// ADD COMMENT
exports.addComment = async (req, res) => {

  try {

    const comment = new Comment({
      postId: req.body.postId,
      userId: req.body.userId,
      text: req.body.text
    });

    await comment.save();

    // find post owner
    const post = await Post.findById(req.body.postId);

    // create notification
    await Notification.create({
      userId: post.userId,
      fromUser: req.body.userId,
      type: "comment",
      postId: req.body.postId
    });

    res.json(comment);

  } catch (err) {

    console.log(err);
    res.status(500).json(err);

  }

};