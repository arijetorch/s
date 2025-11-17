const express = require('express');
const router = express.Router();
const User = require('../models/user');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const multer = require('multer');
const path = require('path');
const verifyJWT = require('../middleware/auth.js');

router.use('/uploads', express.static(path.join(__dirname, 'uploads')));

const storage = multer.diskStorage({
  destination: './uploads/user',
  filename: (req, file, callback) => {
    const date = Date.now();
    const fileExtension = file.mimetype.split('/')[1];
    const fileName = `${date}.${fileExtension}`;
    callback(null, fileName);
  }
});
const upload = multer({ storage: storage });

router.post('/register', upload.single('image'), async (req, res) => {
  try {
    const data = req.body;
    const user = new User(data);
    if (req.file) {
      user.image = req.file.filename;
    }
    const salt = bcrypt.genSaltSync(10);
    const hashedPassword = bcrypt.hashSync(data.password, salt);
    user.password = hashedPassword;
    const savedUser = await user.save();
    savedUser.image = `http://10.0.2.2:3000/uploads/user/${savedUser.image}`;  // Full URL for the image
    res.status(200).send(savedUser);
    console.log("User registered:", savedUser);
  } catch (error) {
    res.status(500).send({ error: error.message });
  }
});

router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    const user = await User.findOne({ email: email });
    console.log(req.body);
    if (!user) {
      return res.status(401).json({ error: "User not found" });
    }
    const validPass =await bcrypt.compareSync(password, user.password);
    if (!validPass) {
      return res.status(401).json({ error: "Email or Password invalid" });
    }
    const imageUrl = user.image ? `http://10.0.2.2:3000/uploads/user/${user.image}` : null;
    const payload = {
      _id: user._id,
      email: user.email,
      name: user.name,
      lastname: user.lastname,  
      job: user.job,
      picture: imageUrl         
    };
    console.log("Payload:", payload);
    const token = jwt.sign(payload, "291023", { expiresIn: '24h' });
    res.status(200).json({
      token,
      user: {
        id: user._id,
        name: user.name,
        lastname: user.lastname, 
        job: user.job,  
        age: user.age,
        like: user.likes,  
        type: user.types,
        bio:user.bio,
        followers: user.followers,
        following: user.following,
        image: imageUrl ,
      }
    });
    console.log(user);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

router.get('/me', verifyJWT, async (req, res) => {
  try {
    const user = await User.findById(req.user._id).select("-password");
    if (!user) {
      return res.status(404).json({ message: "User not found" });
    }
    res.status(200).json({
      name: user.name,
      email: user.email,
      job: user.job || "Unknown",
      age: user.age,
      image: user.image || null,
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

router.get('/getall', async (req, res) => {
  try {
    const users = await User.find();
    res.status(200).send(users);
  } catch (err) {
    res.status(500).send(err);
  }
});

module.exports = router;
