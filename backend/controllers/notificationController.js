const Notification = require("../models/Notification");

exports.createNotification = async (req, res) => {
  try {

    const notification = new Notification(req.body);

    await notification.save();

    res.json(notification);

  } catch (err) {
    res.status(500).json(err);
  }
};

exports.getNotifications = async (req, res) => {

  try {

    const notifications = await Notification.find({
      userId: req.params.userId
    }).sort({ createdAt: -1 });

    res.json(notifications);

  } catch (err) {
    res.status(500).json(err);
  }

};