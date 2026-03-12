const Post = require("../models/Post");
const Notification = require("../models/Notification");

exports.likePost = async (req, res) => {

  try {

    const post = await Post.findById(req.params.id);

    if (!post.likes.includes(req.body.userId)) {
      post.likes.push(req.body.userId);
    }

    await post.save();

    // create notification
    await Notification.create({
      userId: post.userId,
      fromUser: req.body.userId,
      type: "like",
      postId: post._id
    });

    res.json(post);

  } catch (err) {

    res.status(500).json(err);

  }

};