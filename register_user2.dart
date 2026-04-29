import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/custom_textfield.dart';
import 'package:flutter_application_1/components/primarybutton.dart';
import 'package:flutter_application_1/components/secondarybutton.dart';
import 'package:flutter_application_1/model/user_model.dart';
import 'package:flutter_application_1/user/login_screen.dart';
import 'package:flutter_application_1/utils/constants.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';

class RegisterUser2 extends StatefulWidget {
  @override
  State<RegisterUser2> createState() => _RegisterUser2State();
}

class _RegisterUser2State extends State<RegisterUser2> {
  bool isPasswordShown = true;
  bool isrePasswordshown = true;

  final _formKey = GlobalKey<FormState>();

  final _formData = Map<String, Object>();
  bool isLoading = false;

  _onSubmit() async {
    _formKey.currentState!.save();
    if (_formData['password'] != _formData['rpassword']) {
      alertbox(context, "Password and Retyped should be same");
    } else {
      progressCircle(context);
      try {
        setState(() {
          isLoading = true;
        });
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: _formData["cemail"].toString(),
              password: _formData["password"].toString(),
            );
        if (userCredential.user != null) {
          setState(() {
            isLoading = true;
          });
          final v = userCredential.user!.uid;
          DocumentReference<Map<String, dynamic>> db = FirebaseFirestore
              .instance
              .collection('users')
              .doc(v);
          final user = UserModel(
            name: _formData['name'].toString(),
            phone: _formData['phone'].toString(),
            useremail: _formData['cemail'].toString(),
            Trustedemail: _formData['gemail'].toString(),
            id: v,
            type: 'users',
          );
          final jsonData = user.toJson();

          await db.set(jsonData).whenComplete(() {
            goTo(context, LoginScreen());
            setState(() {
              isLoading = false;
            });
          });
        }
      } on FirebaseAuthException catch (e) {
        setState(() {
          isLoading = false;
        });
        if (e.code == 'weak-password') {
          print('The password provided is too weak.');
          alertbox(context, 'The password provided is too weak.');
        } else if (e.code == 'email-already-in-use') {
          print('The account already exists for that email.');
          alertbox(context, 'The account already exists for that email.');
        }
      } catch (e) {
        print(e);
        setState(() {
          isLoading = false;
        });
        alertbox(context, e.toString());
      }
    }

    print(_formData['cemail']);
    print(_formData['password']);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Stack(
            children: [
              isLoading
                  ? progressCircle(context)
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          Container(
                            height: MediaQuery.of(context).size.height * 0.3,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "REGISTER USER",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 40,
                                    fontWeight: FontWeight.bold,
                                    color: primaryColor,
                                  ),
                                ),
                                Image.asset(
                                  "assets/login_logo.png",
                                  height: 100,
                                  width: 100,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            height: MediaQuery.of(context).size.height * 0.75,

                            child: Form(
                              key: _formKey,
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  CustomTextfield(
                                    hintText: "Enter Name",
                                    prefix: Icon(Icons.person),
                                    textInputAction: TextInputAction.next,
                                    keyboardtype: TextInputType.name,
                                    onsave: (name) {
                                      _formData['name'] = name ?? "";
                                    },
                                    validate: (name) {
                                      if (name!.isEmpty || name.length < 3) {
                                        return "Name too short";
                                      }
                                      return null;
                                    },
                                  ),
                                  CustomTextfield(
                                    hintText: "Enter Email",
                                    prefix: Icon(Icons.mail),
                                    textInputAction: TextInputAction.next,
                                    keyboardtype: TextInputType.emailAddress,
                                    onsave: (email) {
                                      _formData['cemail'] = email ?? "";
                                    },
                                    validate: (email) {
                                      if (email!.isEmpty ||
                                          email.length < 3 ||
                                          !email.contains("@")) {
                                        return "Invalid email";
                                      }
                                      return null;
                                    },
                                  ),
                                  CustomTextfield(
                                    hintText:
                                        "Enter Emergency contact's/Guardian Email",
                                    prefix: Icon(Icons.mail),
                                    textInputAction: TextInputAction.next,
                                    keyboardtype: TextInputType.emailAddress,
                                    onsave: (gemail) {
                                      _formData['gemail'] = gemail ?? "";
                                    },
                                    validate: (gemail) {
                                      if (gemail!.isEmpty ||
                                          gemail.length < 3 ||
                                          !gemail.contains("@")) {
                                        return "Invalid email";
                                      }
                                      return null;
                                    },
                                  ),
                                  CustomTextfield(
                                    hintText: "Enter Contact Number",
                                    prefix: Icon(Icons.phone),
                                    textInputAction: TextInputAction.next,
                                    keyboardtype: TextInputType.phone,
                                    onsave: (phone) {
                                      _formData['phone'] = phone ?? "";
                                    },
                                    validate: (phone) {
                                      if (phone!.isEmpty || phone.length < 10) {
                                        return "Invalid Phone Number";
                                      }
                                      return null;
                                    },
                                  ),
                                  CustomTextfield(
                                    hintText: "Enter Password",
                                    isPassword: isPasswordShown,
                                    prefix: Icon(Icons.vpn_key_rounded),
                                    validate: (password) {
                                      if (password!.isEmpty ||
                                          password.length < 7) {
                                        return "Invalid password";
                                      }
                                      return null;
                                    },
                                    onsave: (password) {
                                      _formData['password'] = password ?? "";
                                    },
                                    suffix: IconButton(
                                      onPressed: () {
                                        setState(() {
                                          isPasswordShown = !isPasswordShown;
                                        });
                                      },
                                      icon: isPasswordShown
                                          ? Icon(Icons.visibility_off)
                                          : Icon(Icons.visibility),
                                    ),
                                  ),
                                  CustomTextfield(
                                    hintText: "Re-enter Password",
                                    isPassword: isrePasswordshown,
                                    prefix: Icon(Icons.vpn_key_rounded),
                                    validate: (password) {
                                      if (password!.isEmpty ||
                                          password.length < 7) {
                                        return "Invalid password";
                                      }
                                      return null;
                                    },
                                    onsave: (password) {
                                      _formData['rpassword'] = password ?? "";
                                    },
                                    suffix: IconButton(
                                      onPressed: () {
                                        setState(() {
                                          isrePasswordshown = !isrePasswordshown;
                                        });
                                      },
                                      icon: isrePasswordshown
                                          ? Icon(Icons.visibility_off)
                                          : Icon(Icons.visibility),
                                    ),
                                  ),

                                  PrimaryButton(
                                    title: "REGISTER",
                                    onPressed: () {
                                      if (_formKey.currentState!.validate()) {
                                        _onSubmit();
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),

                          Container(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Already have an account?",
                                  style: TextStyle(fontSize: 18),
                                ),
                                Secondarybutton(
                                  title: "Login",
                                  onPressed: () {
                                    goTo(context, LoginScreen());
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
