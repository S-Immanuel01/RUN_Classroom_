import 'package:flutter/material.dart';
import 'package:students_app/data/constants/colours.dart';

class RegisterationDetailsPage extends StatefulWidget {
  const RegisterationDetailsPage({super.key});

  @override
  State<RegisterationDetailsPage> createState() =>
      _RegisterationDetailsPageState();
}

class _RegisterationDetailsPageState extends State<RegisterationDetailsPage> {
  final List<DetailItem> detailItems = [
    DetailItem(
      header: "Personal Details",
      sub: "Provide your Name and Matriculation number",
    ),
    DetailItem(
      header: "School Registration Details",
      sub: "Provide your faculty, department and level",
    ),
    DetailItem(
      header: "Facial Recognition Details",
      sub:
          "Submit your facial details for subsequent classroom attendance marking",
    ),
  ];
  @override
  Widget build(BuildContext context) {
    Size screenParam = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Register Details",
                style: TextStyle(
                  fontFamily: 'poppins',
                  color: Colours.primary,
                  fontSize: 22,
                ),
                textAlign: TextAlign.left,
              ),
            ),
            SizedBox(height: screenParam.height * .04),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/flowmap.png',
                  height: screenParam.height * .6,
                ),
                Column(
                  spacing: screenParam.height * .08,
                  children:
                      detailItems
                          .map(
                            (item) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.header,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'poppins',
                                    fontSize: 17,
                                  ),
                                ),
                                SizedBox(
                                  width: screenParam.width * .7,
                                  child: Text(
                                    item.sub,
                                    style: TextStyle(fontFamily: 'poppins'),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                  ),
                                ),
                              ],
                            ),
                          )
                          .toList(),
                ),
              ],
            ),
            MaterialButton(
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/personalDetails');
              },
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
                side: BorderSide(color: Colours.primary),
              ),
              child: Text("Start", style: TextStyle(color: Colours.primary)),
            ),
            Spacer(),
            // enter details as specified in your ID card
            Column(
              children: [
                const Divider(),
                Text(
                  "Ensure your details are correctly entered",
                  style: TextStyle(fontFamily: 'poppins'),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class DetailItem {
  final String header;
  final String sub;

  const DetailItem({required this.header, required this.sub});
}
