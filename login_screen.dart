import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/custom_textfield.dart';
import 'package:flutter_application_1/components/primarybutton.dart';
import 'package:flutter_application_1/components/secondarybutton.dart';
import 'package:flutter_application_1/db/sharedpreference.dart';
import 'package:flutter_application_1/emergencyContact/emcontact_register.dart';
import 'package:flutter_application_1/emergencyContact/emerencycontactlogin.dart';
import 'package:flutter_application_1/user/bottompages/home_screen.dart';
import 'package:flutter_application_1/utils/constants.dart';
import 'package:flutter_application_1/user/register_user2.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isPasswordShown = true;
  final _formKey = GlobalKey<FormState>();
  final _formData = Map<String, Object>();
  bool isLoading = false;

  _onSubmit() async {
    _formKey.currentState!.save();

    try {
      setState(() {
        isLoading = true;
      });
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
            email: _formData["email"].toString().trim(),
            password: _formData["password"].toString().trim(),
          );
      if (userCredential.user != null) {
        setState(() {
          isLoading = false;
        });
        FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).get().then((value) => {
          if (value['type']=='TrustedIndividual'){
            mySharedpreference.saveUserType('TrustedIndividual'),
            goTo(context, TrustedHomeScreen()),
          }else{
            mySharedpreference.saveUserType('users'),
             goTo(context, HomeScreen()),
          }
        });
       
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        isLoading = false;
      });
      if (e.code == 'user-not-found') {
        alertbox(context, 'No user found for that email.');
        print('No user found for that email.');
      } else if (e.code == 'wrong-password') {
        alertbox(context, 'Wrong password provided for that user.');
        print('Wrong password provided for that user.');
      }else
      {
        alertbox(context, e.message ?? "Login failed");
      }
    }

    print(_formData['email']);
    print(_formData['password']);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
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
                                  "User Login",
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
                            height: MediaQuery.of(context).size.height * 0.4,

                            child: Form(
                              key: _formKey,
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  CustomTextfield(
                                    hintText: "Enter Email",
                                    prefix: Icon(Icons.mail),
                                    textInputAction: TextInputAction.next,
                                    keyboardtype: TextInputType.emailAddress,
                                    onsave: (email) {
                                      _formData['email'] = email ?? "";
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

                                  PrimaryButton(
                                    title: "LOGIN",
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
                                  "Fogot Password?",
                                  style: TextStyle(fontSize: 18),
                                ),

                                Secondarybutton(
                                  title: "Click Here",
                                  onPressed: () {},
                                ),
                              ],
                            ),
                          ),

                          Secondarybutton(
                            title: "Register new User",
                            onPressed: () {
                              goTo(context, RegisterUser2());
                            },
                          ),
                          Secondarybutton(
                            title: "Register as Emergency Contact",
                            onPressed: () {
                              goTo(context, RegisterEmContact());
                            },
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
