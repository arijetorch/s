const express = require("express");
require("./connect.js");
const cors = require("cors");
const path = require('path');

const app = express();
app.use(cors());
app.use(express.json());
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

const userRouter = require("./router/userControl");
const postRouter = require("./router/postcontrol");

app.use("/user", userRouter);
app.use("/post", postRouter);

app.listen(3000, () => console.log("🚀 Server running on port 3000"));
