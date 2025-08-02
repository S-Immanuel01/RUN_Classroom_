import 'package:flutter/material.dart';
import 'package:students_app/domain/model/course_entity.dart';

class HomeComponentsWidget extends StatefulWidget {
  final Course details;
  final VoidCallback funct;
  final String img;

  const HomeComponentsWidget({
    super.key,
    required this.details,
    required this.funct,
    required this.img,
  });

  @override
  State<HomeComponentsWidget> createState() => _HomeComponentsWidgetState();
}

class _HomeComponentsWidgetState extends State<HomeComponentsWidget> {
  @override
  Widget build(BuildContext context) {
    Size screenParam = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: widget.funct,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10),
        margin: EdgeInsets.fromLTRB(0, 10, 0, 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    margin: EdgeInsets.fromLTRB(10, 0, 10, 0),
                    padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Text(widget.details.type),
                  ),
                ),
                GestureDetector(
                  onTap: () {},
                  child: Container(
                    margin: EdgeInsets.fromLTRB(0, 0, 10, 0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: Colors.black),
                    ),
                    child: Transform.rotate(
                      angle: 90,
                      child: Icon(Icons.arrow_back),
                    ),
                  ),
                ),
              ],
            ),
            const Divider(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: screenParam.width - 40,
                          child: Text(
                            widget.details.title,
                            style: TextStyle(fontSize: 20),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(widget.details.code),
                        SizedBox(height: 10),
                        Container(
                          margin: EdgeInsets.fromLTRB(0, 0, 0, 0),
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black),
                          ),
                          child: Text(widget.details.unit),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    margin: EdgeInsets.fromLTRB(0, 0, 10, 0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFFCDDFE7),
                          Color.fromARGB(255, 111, 165, 189),
                        ],
                      ),
                    ),

                    child: Image.asset("assets/images/${widget.img}"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
