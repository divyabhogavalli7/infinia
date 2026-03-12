const Notification = require("../models/Notification");

await Notification.create({
  userId: post.userId,
  fromUser: req.body.userId,
  type: "save",
  postId: post._id
});