import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:app/models/account.dart';
import 'package:app/screens/social-feed.dart'; // Make sure FeedContent is here
import 'package:app/SignIn-Screen/SignIn.dart';
import 'package:app/Choice-Screen/colors.dart';

class Home extends StatefulWidget {
  final Account account;

  const Home({super.key, required this.account});

  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int index = 2;

  final items = <Widget>[
    Icon(Icons.person, size: 30),
    Icon(Icons.search, size: 30),
    Icon(Icons.home, size: 30),
    Icon(Icons.message, size: 30),
    Icon(Icons.settings, size: 30),
  ];

  late String name;
  late String lastname;
  late int age;
  late int like;
  late String type;
  late String image;
  late String job;

  @override
  void initState() {
    super.initState();
    name = widget.account.name;
    lastname = widget.account.lastName;
    age = widget.account.age;
    like = widget.account.likes;
    type = widget.account.type;
    job = widget.account.job;
    image = widget.account.imageUrl;
  }

  Future<void> _refreshData() async {
    await Future.delayed(Duration(seconds: 1));
    setState(() {
      like += 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: ClipRRect(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(5)),
          child: AppBar(
            backgroundColor: kbackgroundColor,
            automaticallyImplyLeading: false,
            title: Row(
              children: [
                Image.asset('assets/logo.png', width: 25),
                SizedBox(width: 8),
                Text('SKILLSpace',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: NetworkImage(image),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("$name $lastname",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 22)),
                        Text(job),
                        Text('Age: $age'),
                        Text(type),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.thumb_up, size: 16),
                          SizedBox(width: 4),
                          Text("${like}K"),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 35),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refreshData,
                  child: ListView(
                    physics: AlwaysScrollableScrollPhysics(),
                    children: [
                      _buildNavigationButton(Icons.share, 'Networking', () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                FeedContent(account: widget.account),
                          ),
                        );
                      }),
                      _buildNavigationButton(Icons.work, 'Jobs Page', () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                FeedContent(account: widget.account),
                          ),
                        );
                      }),
                      _buildNavigationButton(Icons.people, 'Meetings', () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => SignIn()),
                        );
                      }),
                      _buildNavigationButton(
                          Icons.location_city, 'Coworking Space', () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  FeedContent(account: widget.account)),
                        );
                      }),
                      _buildNavigationButton(Icons.chat_bubble, 'Chat Bot', () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  FeedContent(account: widget.account)),
                        );
                      }),
                      _buildNavigationButton(Icons.person, 'Profile', () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  FeedContent(account: widget.account)),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CurvedNavigationBar(
        backgroundColor: Colors.white,
        index: index,
        height: 60,
        items: items,
        color: kbackgroundColor,
      ),
    );
  }

  Widget _buildNavigationButton(
      IconData icon, String text, VoidCallback onTap) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.deepPurple),
              SizedBox(width: 16),
              Text(text),
            ],
          ),
          IconButton(
            onPressed: onTap,
            icon: Icon(Icons.arrow_forward_ios, size: 15),
          ),
        ],
      ),
    );
  }
}
