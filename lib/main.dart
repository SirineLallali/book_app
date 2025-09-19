import 'dart:io';
import 'package:book_app/books_controller.dart';
import 'package:book_app/profiles_controller.dart';
import 'package:book_app/vendors_controller.dart';
import 'package:book_app/wishlists_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:book_app/functions.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

class CurrentUserNotifier extends Notifier<User?> {
  @override
  User? build() {
    final supabase = Supabase.instance.client;

    state = supabase.auth.currentUser;

    supabase.auth.onAuthStateChange.listen((event) {
      state = event.session?.user; 
    });

    return state;
  } }
  final currentUserProvider =
    NotifierProvider<CurrentUserNotifier, User?>(CurrentUserNotifier.new);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_API_URL']!,
    anonKey: dotenv.env['SUPABASE_API_KEY']!,
  );
  runApp(ProviderScope(child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Consumer(
        builder: (context, ref, child) {
          final User? currentUser = ref.watch(currentUserProvider);
          return Scaffold(
            body:
                currentUser != null
                    ? BottomNavigation()
                    : SignupPage(),
          );
        },
      ), );}}


class SigninPage extends StatefulWidget {
  const SigninPage({super.key,});

  @override
  State<SigninPage> createState() => _SigninPageState();
}

class _SigninPageState extends State<SigninPage> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true, 
      appBar: AppBar(
          leading: Padding(
            padding: const EdgeInsets.only(left: 20),
            child: IconButton(onPressed: () {} ,icon: Icon(Icons.arrow_back_rounded, size: 33)),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
          child: ListView(
            children: [
              Text('Welcome Back 👋', 
              style: GoogleFonts.openSans(
                fontSize: 30, 
                fontWeight: FontWeight.bold)),
              SizedBox(height: 10,),
              Text('Sign to your account', 
              style: TextStyle(
                color: Colors.grey[500], 
                fontSize: 18.9),),
              SizedBox(height: 30,),
              Text('Email', 
              style: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold),),
              SizedBox(height: 8,),
              EnterEmail(controller: emailController,),
              SizedBox(height: 25,),
              Text('Password', 
              style: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold),),
                SizedBox(height: 8,),
                Entermdp(controller: passwordController,),
                Padding(padding: EdgeInsetsGeometry.only(top: 15), child: GestureDetector(
                  onTap: () {
                      Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                      builder: (context) => const ForgotPwd(),
                      ),
                    );
                  },
                  child: Text('Forgot Password ?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color.fromARGB(255, 120, 77, 180)),)),),
                SizedBox(height: 28,),
                LogButton(text: 'Login', emailController: emailController, passwordController: passwordController,),
                SizedBox(height: 28,),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                Text('Don’t have an account?', style: TextStyle( fontSize: 19, color: Colors.grey[500] ),),
                SizedBox(width: 3,),
                GestureDetector(onTap: () {
                    Navigator.pop(context);
                },child: Text('Sign Up', style: TextStyle(color: Color.fromARGB(255, 120, 77, 180), fontSize: 18, fontWeight: FontWeight.w600) ,)),
              ],),
              SizedBox(height: 30,),
              Row(children: [
                Expanded(child: Divider(color: Colors.grey[500],)),
                Padding(padding: EdgeInsetsGeometry.symmetric(horizontal: 8), child: Text('Or with', style: TextStyle(fontSize: 16.5, color: Colors.grey[500]),) ,),
                Expanded(child: Divider(color: Colors.grey[500],)),
              ],),
              SizedBox(height: 25,),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (){}, 
                  style: TextButton.styleFrom(
                    side: BorderSide(
                      color: const Color.fromARGB(255, 197, 197, 197)
                    ),
                    padding: EdgeInsets.symmetric(vertical: 13 )),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image(height: 20,image: AssetImage('assets/google_logo_icon_169090.png')),
                        SizedBox(width: 20,),
                        Text('Sign in with Google', style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.w500),),
                      ],
                    )
                    )
                ),
                SizedBox(height: 15,),
                SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (){}, 
                  style: TextButton.styleFrom(
                    side: BorderSide(
                      color: const Color.fromARGB(255, 197, 197, 197)
                    ),
                    padding: EdgeInsets.symmetric(vertical: 13 )),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.apple, color: Colors.black, size: 25,),
                        SizedBox(width: 20,),
                        Text('Sign in with Apple', style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.w500),),
                      ],
                    )
                    )
                ),
            ],
          ),
        ) ,
    );
  }
}

class LogButton extends ConsumerStatefulWidget {
  final TextEditingController? emailController;
  final TextEditingController? passwordController;
  final TextEditingController? nameController;
  final TextEditingController? passwordControllerBis;
  final String text; 
  const LogButton({
    super.key,
    required this.text,
    this.emailController,
    this.passwordController,
    this.nameController,
    this.passwordControllerBis
  });

  @override
  ConsumerState<LogButton> createState() => _LogButtonState();
}

class _LogButtonState extends ConsumerState<LogButton> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () async {if (widget.text == 'Register'){
          if (widget.passwordController!.text == widget.passwordControllerBis!.text ) {
            final result = await signUp(widget.emailController!.text, widget.passwordController!.text, widget.nameController!.text, ref);
         result.fold(
          (error){
            ScaffoldMessenger.of(
                context,
            ).showSnackBar(SnackBar(content: Text(error)));
          }, (user){
            ref.read(profileControllerProvider.notifier).addProfile();
            ScaffoldMessenger.of(
                context,
            ).showSnackBar(SnackBar(content: Text('Sign in Successfully')));
              Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (context) => const BottomNavigation(),),);
          });
          }
         else{
          ScaffoldMessenger.of(
                context,
            ).showSnackBar(SnackBar(content: Text('Error when entering password')));
        } 
        }
        else if (widget.text == 'Login'){
         final result = await signIn(widget.emailController!.text, widget.passwordController!.text);
         result.fold(
          (error){
            ScaffoldMessenger.of(
                context,
            ).showSnackBar(SnackBar(content: Text(error)));
          }, (user){
              ScaffoldMessenger.of(
                context,
            ).showSnackBar(SnackBar(content: Text('Log in Successfully')));
              Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (context) => const BottomNavigation(),),);
                      });
        }
        else if(widget.text == 'Send'){
          await resetPassword(widget.emailController!.text); 
          // ignore: duplicate_ignore
          // ignore: use_build_context_synchronously
          Navigator.of(context).push(
          MaterialPageRoute<void>(
          builder: (context) => VerificationCode(
          email: widget.emailController!.text,
      ),
    ),
  );
        }
        else if(widget.text == 'Send & Login'){
          if (widget.passwordController!.text == widget.passwordControllerBis!.text ) {
            await newPassword(widget.passwordController!.text);
            ScaffoldMessenger.of(
                // ignore: duplicate_ignore
                // ignore: use_build_context_synchronously
                context,
            ).showSnackBar(SnackBar(content: Text('Log in Successfully')));
            // ignore: duplicate_ignore
            // ignore: use_build_context_synchronously
            Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
          builder: (context) => HomePage(),
           ),
            );
          }
          else {
              ScaffoldMessenger.of(
                context,
            ).showSnackBar(SnackBar(content: Text('Error when entering password')));
          }
        }
        }, 
        style: TextButton.styleFrom(
          backgroundColor: Color.fromARGB(255, 120, 77, 180) ,
          padding: EdgeInsets.symmetric(vertical: 13 )),
          child: Text(widget.text, 
            style: TextStyle(
              fontWeight: FontWeight.bold, 
              fontSize: 18, 
              color: Colors.white),
            )
          )
      );
  }
}

class EnterEmail extends StatefulWidget {
  final TextEditingController controller ;
  const EnterEmail({
    super.key,
    required this.controller
  });

  @override
  State<EnterEmail> createState() => _EnterEmailState();
}

class _EnterEmailState extends State<EnterEmail> {
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      style: TextStyle(
        fontSize: 20, 
        fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        hintText: 'Your email', 
        filled: true, 
        fillColor: const Color.fromARGB(255, 239, 239, 239) ,
        hintStyle: TextStyle(
          color: Colors.grey[400], 
          fontSize: 20, 
          fontWeight: FontWeight.normal), 
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10), 
          borderSide: BorderSide.none,),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10), 
          borderSide: BorderSide.none,), 
        contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 13)
        ),
        );
  }
}

class Entermdp extends StatefulWidget {
  final TextEditingController controller ;
  const Entermdp({super.key, required this.controller});

  @override
  State<Entermdp> createState() => _EntermdpState();
}

class _EntermdpState extends State<Entermdp> {
  bool visible = false;
  @override
  Widget build(BuildContext context) {
    return  TextField(
                controller: widget.controller,
                obscureText: visible ? false : true ,
                style: TextStyle(
                  fontSize: 20, 
                  fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  suffixIcon: IconButton( onPressed: () {
                    setState(() {
                      visible = !visible;
                      }
                      );
                      }, 
                    icon: Icon( visible ? Icons.visibility_outlined: Icons.visibility_off_outlined, color: Colors.grey[500],)) ,
                  hintText: 'Your password', 
                  filled: true, 
                  fillColor: const Color.fromARGB(255, 239, 239, 239) ,
                  hintStyle: TextStyle(
                    color: Colors.grey[400], 
                    fontSize: 20, 
                    fontWeight: FontWeight.normal), 
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10), 
                    borderSide: BorderSide.none,),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10), 
                    borderSide: BorderSide.none,), 
                  contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 13)
                  ),
                  );
  }
}

class SignupPage extends StatefulWidget {
  const SignupPage
({super.key,});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController1 = TextEditingController();
  TextEditingController passwordController2 = TextEditingController();
  TextEditingController nameController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, 
      appBar: AppBar(
          leading: Padding(
            padding: const EdgeInsets.only(left: 20),
            child: IconButton(onPressed: () {} ,icon: Icon(Icons.arrow_back_rounded, size: 33)),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
          child: ListView(
            children: [
              Text('Sign Up', 
              style: GoogleFonts.openSans(
                fontSize: 30, 
                fontWeight: FontWeight.bold)),
              SizedBox(height: 10,),
              Text('Create account and choose favorite menu', 
              style: TextStyle(
                color: Colors.grey[500], 
                fontSize: 18.9),),
              SizedBox(height: 27,),
              Text('Name', 
              style: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold),),
              SizedBox(height: 8,),
              TextField(
                controller: nameController,
                style: TextStyle(
                 fontSize: 20, 
                 fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                 hintText: 'Your name', 
                 filled: true, 
                 fillColor: const Color.fromARGB(255, 239, 239, 239) ,
                 hintStyle: TextStyle(
                  color: Colors.grey[400], 
                  fontSize: 20, 
                  fontWeight: FontWeight.normal), 
                  focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10), 
                  borderSide: BorderSide.none,),
                  enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10), 
                  borderSide: BorderSide.none,), 
                contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 13)
                ),
                ),
                SizedBox(height: 25,),
              Text('Email', 
              style: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold),),
              SizedBox(height: 8,),
              EnterEmail(controller: emailController,),
                SizedBox(height: 25,),
              Text('Password', 
              style: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold),),
                SizedBox(height: 8,),
                Entermdp(controller: passwordController1,),
                SizedBox(height: 27,),
                Text('Confirm Password', 
              style: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold),),
                Entermdp(controller: passwordController2,),
                SizedBox(height: 50,),
              LogButton(text: 'Register', nameController: nameController, emailController: emailController, passwordController: passwordController1, passwordControllerBis: passwordController2,),
                SizedBox(height: 27,),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                Text('Have an account?', style: TextStyle( fontSize: 19, color: Colors.grey[500] ),),
                SizedBox(width: 3,),
                GestureDetector(onTap: () {
                    Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const SigninPage(),),);
                },child: Text('Sign In', style: TextStyle(color: Color.fromARGB(255, 120, 77, 180), fontSize: 18, fontWeight: FontWeight.w600) ,)),
              ],),
              SizedBox(height: 40,),
              Align(
                alignment: Alignment.bottomCenter, // place en bas-centre
                child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                Text('By clicking Register, you agree to our', style: TextStyle( fontSize: 16, color: Colors.grey[500] ),),
                SizedBox(width: 3,),
                Text('Terms and Data Policy', style: TextStyle(color: Color.fromARGB(255, 120, 77, 180), fontSize: 16, fontWeight: FontWeight.w600) ,),
              ],) ),
              SizedBox(height: 20,)
            ],
          ),
        ) ,
    );
  }
}

class ForgotPwd extends StatefulWidget {
  const ForgotPwd({super.key});

  @override
  State<ForgotPwd> createState() => _ForgotPwdState();
}

class _ForgotPwdState extends State<ForgotPwd> {
  bool emailClicked = false;
  bool phoneClicked = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, 
      appBar: AppBar(
          leading: Padding(
            padding: const EdgeInsets.only(left: 20),
            child: IconButton(onPressed: () {
              Navigator.pop(context); 
            } ,icon: Icon(Icons.arrow_back_rounded, size: 33)),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
          child: Column(
            mainAxisSize: MainAxisSize.min ,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Forgot Password', 
              style: GoogleFonts.openSans(
                fontSize: 30, 
                fontWeight: FontWeight.bold)),
              SizedBox(height: 10,),
              Text('Select which contact details should we use to reset your password', 
              style: TextStyle(
                color: Colors.grey[500], 
                fontSize: 18.9),),
              SizedBox(height: 28,),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                ElevatedButton(onPressed: (){
                  setState(() {
                    emailClicked = !emailClicked;
                    phoneClicked = false;
                  });
                },style: TextButton.styleFrom(
                shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
                padding: EdgeInsets.symmetric(vertical: 0, horizontal: 18 ), side: emailClicked ? BorderSide(color: Color.fromARGB(255, 120, 77, 180), width: 1.5) : BorderSide.none),child: SizedBox(
                  height: 170,
                  width: 139,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    SizedBox(height: 42,),
                    Row(
                      children: [
                        SizedBox(width: 20,),
                        Icon(Icons.email, color: Color.fromARGB(255, 120, 77, 180), size: 27,),
                      ],
                    ),
                    SizedBox(height: 30,),
                    Text('Email', style: TextStyle(fontSize: 17, color: Colors.black, fontWeight: FontWeight.w600),),
                    SizedBox(height: 2,),
                    Text('Send to your email', style: TextStyle(fontSize: 16.6, color: Colors.grey[500], fontWeight: FontWeight.w400),)
                  ],),
                ) ),
                ElevatedButton(onPressed: (){
                  setState(() {
                    phoneClicked = !phoneClicked;
                    emailClicked = false;
                  });
                },style: TextButton.styleFrom(
                shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
                padding: EdgeInsets.symmetric(vertical: 0, horizontal: 18 ), side: phoneClicked ? BorderSide(color: Color.fromARGB(255, 120, 77, 180), width: 1.5) : BorderSide.none),child: SizedBox(
                  height: 170,
                  width: 139,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    SizedBox(height: 42,),
                    Row(
                      children: [
                        SizedBox(width: 20,),
                        Icon(Icons.phone, color: Color.fromARGB(255, 120, 77, 180), size: 28,),
                      ],
                    ),
                    SizedBox(height: 30,),
                    Text('Phone Number', style: TextStyle(fontSize: 17, color: Colors.black, fontWeight: FontWeight.w600),),
                    SizedBox(height: 2,),
                    Text('Send to your phone', style: TextStyle(fontSize: 16, color: Colors.grey[500], fontWeight: FontWeight.w400),)
                  ],),
                ) )
               ],
              ),
              SizedBox(height: 60,),
              SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: ()  {
          if (emailClicked) {
              Navigator.push(
              context,
              MaterialPageRoute<void>(
              builder: (context) => const EnterMailPwd(),
            ),
          );
          }
          else if (phoneClicked) {
            ScaffoldMessenger.of(
                context,
            ).showSnackBar(SnackBar(content: Text('This option is diabled, Choose Email instead')));
          }
          else{
            ScaffoldMessenger.of(
                context,
            ).showSnackBar(SnackBar(content: Text('Select one option')));
          }
        }, 
        style: TextButton.styleFrom(
          backgroundColor: Color.fromARGB(255, 120, 77, 180) ,
          padding: EdgeInsets.symmetric(vertical: 13 )),
          child: Text('Continue', 
            style: TextStyle(
              fontWeight: FontWeight.bold, 
              fontSize: 18, 
              color: Colors.white),
            )
          )
      )
            ],
          ),
        ) ,
    );
  }
}

class EnterMailPwd extends StatefulWidget {
  const EnterMailPwd({super.key});

  @override
  State<EnterMailPwd> createState() => _EnterMailPwdState();
}

class _EnterMailPwdState extends State<EnterMailPwd> {
  TextEditingController emailController=TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, 
      appBar: AppBar(
          leading: Padding(
            padding: const EdgeInsets.only(left: 20),
            child: IconButton(onPressed: () {
              Navigator.pop(context);
            } ,icon: Icon(Icons.arrow_back_rounded, size: 33)),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
          child: Column(
            mainAxisSize: MainAxisSize.min ,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Reset Password', 
              style: GoogleFonts.openSans(
                fontSize: 30, 
                fontWeight: FontWeight.bold)),
              SizedBox(height: 10,),
              Text('Please enter your email, we will send verification code to your email.', 
              style: TextStyle(
                color: Colors.grey[500], 
                fontSize: 18.9),),
              SizedBox(height: 27,),
              Text('Email', 
              style: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold),),
              SizedBox(height: 8,),
              EnterEmail(controller: emailController,),
              SizedBox(height: 28,),
              LogButton(text: 'Send', emailController: emailController,)
            ],
          ),
        ) ,
    );
  }
}

class VerificationCode extends StatefulWidget {
  final String email;
  const VerificationCode({super.key, required this.email});

  @override
  State<VerificationCode> createState() => _VerificationCodeState();
}

class _VerificationCodeState extends State<VerificationCode> {
  bool cont = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, 
      appBar: AppBar(
          leading: Padding(
            padding: const EdgeInsets.only(left: 20),
            child: IconButton(onPressed: () {
              Navigator.pop(context);
            } ,icon: Icon(Icons.arrow_back_rounded, size: 33)),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
          child: Column(
            mainAxisSize: MainAxisSize.min ,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('Verification Code', 
              style: GoogleFonts.openSans(
                fontSize: 30, 
                fontWeight: FontWeight.bold)),
              SizedBox(height: 10,),
              Text('Please enter the code we just sent to email', 
              style: TextStyle(
                color: Colors.grey[500], 
                fontSize: 18.4),),
              SizedBox(height: 2,),
              Text(' ${widget.email}', style: TextStyle(
                color: Colors.black, 
                fontSize: 18.4), ),
              SizedBox(height: 40,),
              OtpTextField(
                fieldWidth: 50,
                disabledBorderColor : Color(0xFFE7E7E7),
                textStyle: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                numberOfFields: 6,
                filled: true,
                fillColor: const Color.fromARGB(255, 241, 241, 241),
                focusedBorderColor: Color.fromARGB(255, 120, 77, 180),
                showFieldAsBox: true, 
                onSubmit: (String verificationCode) async {
                 final result = await verifyOtp(widget.email, verificationCode);
                 result.fold(
                 (error){
                  cont = false;
                   ScaffoldMessenger.of(
                context,
                 ).showSnackBar(SnackBar(content: Text(error)));
                  }, (user){
                cont = true;
              ScaffoldMessenger.of(
                context,
            ).showSnackBar(SnackBar(content: Text('Code Entered Successfully')));
                });
                }, // end onSubmit
               ),
               SizedBox(height: 30,),
                Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                Text('If you didnt recieve a code ?', style: TextStyle( fontSize: 19, color: Colors.grey[500] ),),
                SizedBox(width: 3,),
                GestureDetector(onTap: () async {
                 await resetPassword(widget.email);    
                },child: Text('Resend', style: TextStyle(color: Color.fromARGB(255, 120, 77, 180), fontSize: 18, fontWeight: FontWeight.w600) ,)),
              ],),
              SizedBox(height: 50,),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                 onPressed: ()  { 
                  if (cont) {
                    Navigator.push(
                context,
                MaterialPageRoute<void>(
                builder: (context) => const Resetpwd() ,
                            ),
                          );
                  }
                        }, 
                        style: TextButton.styleFrom(
                          backgroundColor: Color.fromARGB(255, 120, 77, 180) ,
                          padding: EdgeInsets.symmetric(vertical: 13 )),
                          child: Text('Continue', 
                            style: TextStyle(
                fontWeight: FontWeight.bold, 
                fontSize: 18, 
                color: Colors.white),
                            )
                ),
              )
            ],
          ),
        ) ,
    );
  }
}

class Resetpwd extends StatefulWidget {
  const Resetpwd({super.key});

  @override
  State<Resetpwd> createState() => _ResetpwdState();
}

class _ResetpwdState extends State<Resetpwd> {
  TextEditingController passwordController1 = TextEditingController();
  TextEditingController passwordController2 = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, 
      appBar: AppBar(
          leading: Padding(
            padding: const EdgeInsets.only(left: 20),
            child: IconButton(onPressed: () {} ,icon: Icon(Icons.arrow_back_rounded, size: 33)),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
          child: Column(
            mainAxisSize: MainAxisSize.min ,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('New Password', 
              style: GoogleFonts.openSans(
                fontSize: 30, 
                fontWeight: FontWeight.bold)),
              SizedBox(height: 10,),
              Text('Create your new password, so you can login to your account', 
              style: TextStyle(
                color: Colors.grey[500], 
                fontSize: 18.9),),
              SizedBox(height: 27,),
              Text('Name', 
              style: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold),),
              SizedBox(height: 8,),
              Text('New Password', 
              style: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold),),
                SizedBox(height: 8,),
                Entermdp(controller: passwordController1,),
                SizedBox(height: 27,),
                Text('Confirm Password', 
              style: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold),),
                SizedBox(height: 8,),
                Entermdp(controller: passwordController2,),
                SizedBox(height: 27,),
                LogButton(text: 'Send & Login', passwordController: passwordController1, passwordControllerBis: passwordController2)
            ],
          ),
        ) ,
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: MediaQuery.of(context).size.height * 0.07 ,
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: IconButton(onPressed: () {
            } ,icon: Icon(Icons.notifications_active_outlined, size: 30)),
          ),
        ],
        title: Text('Home', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),),
        centerTitle: true,
          leading: Padding(
            padding: const EdgeInsets.only(left: 20),
            child: IconButton(onPressed: () {
            } ,icon: Icon(Icons.search_rounded, size: 33)),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
          child: ListView(
            children: [
              Publication(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween ,
                children: [
                  Text('Top of week', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22),),
                  GestureDetector(onTap: () {
                    Navigator.push(
                      context,
                MaterialPageRoute<void>(
                builder: (context) => const Scaffold(body: SafeArea(child: BooksGrid()),) ),);
                  },child: Text('See all', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: Color.fromARGB(255, 120, 77, 180)), ))
                ],
              ),
              SizedBox(height: 14,),
              //Container(color: Colors.amber, width: 100, height: 100,),
              SizedBox(height: 300,child: CreateBooks()),
              SizedBox(height: 15,),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween ,
                children: [
                  Text('Best vendors', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22),),
                  GestureDetector(onTap: (){
                  Navigator.push(
                      context,
                MaterialPageRoute<void>(
                builder: (context) => const Scaffold(body: SafeArea(child: VendorsGrid()),) ),);
                  },child: Text('See all', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: Color.fromARGB(255, 120, 77, 180)), )),
                ],
              ),
              SizedBox(height: 14,),
              SizedBox(height: 90, child: CreateVendors(),)
            ],
          ),
        )
    );
  }
}

class CreateBooks extends ConsumerStatefulWidget {
  const CreateBooks({super.key});

  @override
  ConsumerState<CreateBooks> createState() => _CreateBooksState();
}

class _CreateBooksState extends ConsumerState<CreateBooks> {
  @override
  Widget build(BuildContext context) {
    final booksAsync = ref.watch(bookControllerProvider);
    final vendorsAsync = ref.watch(vendorControllerProvider);
    return vendorsAsync.when(
  data: (vendors) {
    return booksAsync.when(
      data: (books) {
        return ListView.separated(
        separatorBuilder: (context, index) => SizedBox(width: 15,),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index){
          final book = books[index];
           return BookCardView(book: book, vendors: vendors,);
        },
        itemCount: (books.length > 6) ? 6 : books.length,
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (e, _) => Text("Erreur books: $e"),
    );
  },
  loading: () => const CircularProgressIndicator(),
  error: (e, _) => Text("Erreur vendors: $e"),
); 
  }
}

class BooksGrid extends ConsumerStatefulWidget {
  const BooksGrid({super.key});

  @override
  ConsumerState<BooksGrid> createState() => _BooksGridState();
}

class _BooksGridState extends ConsumerState<BooksGrid> {
  @override
  Widget build(BuildContext context) {
    final booksAsync = ref.watch(bookControllerProvider);
    final vendorsAsync = ref.read(vendorControllerProvider);
    return vendorsAsync.when(
  data: (vendors) {
    return booksAsync.when(
      data: (books) {
        return CustomScrollView(
  slivers: [
    SliverAppBar(
      toolbarHeight: MediaQuery.of(context).size.height * 0.07 ,
      leading: Padding(
            padding: const EdgeInsets.only(left: 20),
            child: IconButton(onPressed: () {
             Navigator.pop(context); 
            } ,icon: Icon(Icons.arrow_back_rounded, size: 33)),
          ),
      title: Text('Books', style: TextStyle(fontSize: 30,fontWeight: FontWeight.bold,),),
      centerTitle: true,
      pinned: true,
      actions: [
        Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton(onPressed: () {} ,icon: Icon(Icons.search_rounded, size: 33)),
          ),
      ],
    ),
    SliverList(
      delegate: SliverChildListDelegate([
        Padding(padding: EdgeInsetsGeometry.only(left: 35),child: Text('Our Books', style: TextStyle(fontSize: 17,fontWeight: FontWeight.w500, color: Colors.grey[500]),)),
        SizedBox(height: 2,),
        Padding(
          padding: EdgeInsetsGeometry.only(left: 35),
          child: Text('Books', style: TextStyle(fontSize: 27,fontWeight: FontWeight.bold,color: Color.fromARGB(255, 120, 77, 180)),),
        ),
        SizedBox(height: 20,)
      ]),
    ),
    SliverPadding(
      padding:const EdgeInsets.only(bottom: 20),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 0,      // vertical spacing
          crossAxisSpacing: 0,     // horizontal spacing
          childAspectRatio: 0.68,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final book = books[index];
             return Center(child: BookCardView(book: book, vendors: vendors,));
          },
          childCount: books.length,
        ),
      ),
    ),
  ],
);
      },
      loading: () => const CircularProgressIndicator(),
      error: (e, _) => Text("Erreur books: $e"),
    );
  },
  loading: () => const CircularProgressIndicator(),
  error: (e, _) => Text("Erreur vendors: $e"),
);
  }
}

class BookCardView extends StatelessWidget {
  final Book book; 
  final List<Vendor> vendors;
  const BookCardView({super.key,required this.book, required this.vendors});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (BuildContext context) {
            return Container(
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 248, 248, 248),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(50),
                  topRight: Radius.circular(50),
                ),
              ),
              height: MediaQuery.of(context).size.height * 0.94,
              width: double.infinity, // Set your desired height
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: 
                BookCard(book: book, vendors: vendors,),
              ),
            );
          },
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(8),child: Image(image: NetworkImage(book.coverUrl), height: 190 , width: 150 , fit: BoxFit.fill,)),
          SizedBox(height: 10,),
          SizedBox(width: 150,child: Text(book.title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17.5),)),
          SizedBox(height: 2,),
          Text('\$${book.price}', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: Color.fromARGB(255, 120, 77, 180) ),),
        ],
      ),
    );
  }
}

class BookCard extends ConsumerStatefulWidget {
  final Book book;
  final List<Vendor> vendors;
  const BookCard({super.key, required this.book, required this.vendors});

  @override
  ConsumerState<BookCard> createState() => _BookCardState();
}

class _BookCardState extends ConsumerState<BookCard> {
  bool isClicked1 = false;

  bool isClicked2 = false;

  bool isClicked3 = false;

  bool isClicked4 = false;

  bool isClicked5 = false;
 
  late bool isLiked ;
  @override
  Widget build(BuildContext context) {
  final Vendor vendor = widget.vendors.singleWhere((item) => item.id == widget.book.idVendor,);
      return Padding(
      padding: const EdgeInsets.all(10),
      child: ListView(
        children: [
          Center(
            child: Container(
                constraints: BoxConstraints(maxWidth: 70),
                width: 70,
                height: 5,
                 decoration: BoxDecoration(
                 color: const Color.fromARGB(255, 211, 211, 211),
                 borderRadius: BorderRadius.circular(10),
                ),
               ),
          ),
          SizedBox(height: 20,),
          Center(child: ClipRRect(borderRadius: BorderRadius.circular(8),child: Image(image: NetworkImage(widget.book.coverUrl), height: 400 , width: 300 , fit: BoxFit.fill,))),
          SizedBox(height: 10,),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(width: 300,child: Text(widget.book.title, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 28),)),
             HeartIcon(bookId: widget.book.id),
            ]
          ),
          Align(alignment: Alignment.topLeft,child: ClipRRect(borderRadius: BorderRadius.circular(8),child: Image(image: NetworkImage(vendor.coverUrl), height: 50 , width: 150 , fit: BoxFit.scaleDown,))),
          SizedBox(height: 10,),
          Text(widget.book.description, style: TextStyle(fontSize: 17, color: Colors.grey[500]),),
          SizedBox(height: 20,),
          Text('Review', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22),),
          SizedBox(height: 2,),
          Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
          GestureDetector(onTap: () {
            setState(() {
            });
            isClicked1 = !isClicked1;
          } ,child: Icon(Icons.star_rounded, size: 32, color: isClicked1 ? const Color.fromARGB(255, 255, 213, 0) : Colors.black)),
          SizedBox(width: 1,),
          GestureDetector(onTap: () {
            setState(() {
            });
            isClicked2 = !isClicked2;
          } ,child: Icon(Icons.star_rounded, size: 32, color: isClicked2 ? const Color.fromARGB(255, 255, 213, 0) : Colors.black)),
          SizedBox(width: 1,),
          GestureDetector(onTap: () {
            setState(() {
            });
            isClicked3 = !isClicked3;
          } ,child: Icon(Icons.star_rounded, size: 32, color: isClicked3 ? const Color.fromARGB(255, 255, 213, 0) : Colors.black)),
          SizedBox(width: 1,),
          GestureDetector(onTap: () {
            setState(() {
            });
            isClicked4 = !isClicked4;
          } ,child: Icon(Icons.star_rounded, size: 32, color: isClicked4 ? const Color.fromARGB(255, 255, 213, 0) : Colors.black)),
          SizedBox(width: 1,),
          GestureDetector(onTap: () {
            setState(() {
            });
            isClicked5 = !isClicked5;
          } ,child: Icon(Icons.star_rounded, size: 32, color: isClicked5 ? const Color.fromARGB(255, 255, 213, 0) : Colors.black)),
        ],),
        SizedBox(height: 20,),
          Text('\$${widget.book.price.toString()}',style: TextStyle(color: Color.fromARGB(255, 120, 77, 180), fontWeight: FontWeight.w600, fontSize: 20),),
      
        ],
      ),
    );
    
  }
}

class HeartIcon extends ConsumerStatefulWidget {
  final int bookId;
  const HeartIcon({super.key, required this.bookId});

  @override
  ConsumerState<HeartIcon> createState() => _HeartIconState();
}

class _HeartIconState extends ConsumerState<HeartIcon> {
  late bool isLiked;
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final wishlistAsync =  ref.watch(wishlistControllerProvider);
  return wishlistAsync.when(
    error:  (e, _) => Center(child: Text("Error: $e")),
    loading:  () => const Center(child: CircularProgressIndicator()),
    data: (wishlists) {
      final wishlist1 = wishlists.cast<Wishlist?>().singleWhere(
        (item) => item!.bookId == widget.bookId && item.userId == user!.id,
        orElse: () => null,
        );
        if (wishlist1 == null) {
          isLiked = false;
        }
        else {
          isLiked = true;
        }
    return IconButton(onPressed: () async {
                setState(() {
                  isLiked = !isLiked ;
                });
                final wishlist = await ref.read(wishlistControllerProvider.notifier).fetchWishlistBook(widget.bookId);
                if (wishlist == null) {
                  await ref.read(wishlistControllerProvider.notifier).addWishlist(widget.bookId);
                }
                else {
                  await ref.read(wishlistControllerProvider.notifier).deleteWishlist(widget.bookId);
                }
              }, icon: Icon(isLiked ? Icons.favorite_rounded : Icons.favorite_outline_rounded, size: 30,color: isLiked ? Color.fromARGB(255, 120, 77, 180) : Color.fromARGB(255, 211, 211, 211)));
  });
  }
}

class VendorCard extends StatefulWidget {
  final Vendor vendor; 
  const VendorCard({super.key,required this.vendor});

  @override
  State<VendorCard> createState() => _VendorCardState();
}

class _VendorCardState extends State<VendorCard> {
  bool isClicked1 = false;

  bool isClicked2 = false;

  bool isClicked3 = false;

  bool isClicked4 = false;

  bool isClicked5 = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(borderRadius: BorderRadius.circular(8),child: Container(
          color: const Color.fromARGB(255, 234, 232, 232),
          width: 110,
          height: 110,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Image(image: NetworkImage(widget.vendor.coverUrl), fit: BoxFit.scaleDown,),
          ),
        )),
        SizedBox(height: 10,),
        SizedBox(width: 110,child: Text(widget.vendor.title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18.5),)),
        SizedBox(height: 2,),
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
          GestureDetector(onTap: () {
            setState(() {
            });
            isClicked1 = !isClicked1;
          } ,child: Icon(Icons.star_rounded, size: 21.5, color: isClicked1 ? const Color.fromARGB(255, 255, 213, 0) : Colors.black)),
          SizedBox(width: 1,),
          GestureDetector(onTap: () {
            setState(() {
            });
            isClicked2 = !isClicked2;
          } ,child: Icon(Icons.star_rounded, size: 21.5, color: isClicked2 ? const Color.fromARGB(255, 255, 213, 0) : Colors.black)),
          SizedBox(width: 1,),
          GestureDetector(onTap: () {
            setState(() {
            });
            isClicked3 = !isClicked3;
          } ,child: Icon(Icons.star_rounded, size: 21.5, color: isClicked3 ? const Color.fromARGB(255, 255, 213, 0) : Colors.black)),
          SizedBox(width: 1,),
          GestureDetector(onTap: () {
            setState(() {
            });
            isClicked4 = !isClicked4;
          } ,child: Icon(Icons.star_rounded, size: 21.5, color: isClicked4 ? const Color.fromARGB(255, 255, 213, 0) : Colors.black)),
          SizedBox(width: 1,),
          GestureDetector(onTap: () {
            setState(() {
            });
            isClicked5 = !isClicked5;
          } ,child: Icon(Icons.star_rounded, size: 21.5, color: isClicked5 ? const Color.fromARGB(255, 255, 213, 0) : Colors.black)),
        ],)
      ],
    );
  }
}

class VendorsGrid extends ConsumerStatefulWidget {
  const VendorsGrid({super.key,});

  @override
  ConsumerState<VendorsGrid> createState() => _VendorsGridState();
}

class _VendorsGridState extends ConsumerState<VendorsGrid> {
  String selectedCategory = 'all';
  bool clickedAll = true; 
  bool clickedBooks = false;
  bool clickedPoems = false; 
  bool clickedFor = false ; 
  bool clickedStat = false ;
  @override
  Widget build(BuildContext context) {
     final vendorsAsync = ref.watch(vendorControllerProvider);
    return vendorsAsync.when(
      error: (e, _) => Center(child: Text("Error: $e")),
      loading: () => const Center(child: CircularProgressIndicator()), 
      data: (vendors) {
       List<Vendor> vendorsList = [] ;
        if (selectedCategory == "all") { 
          vendorsList = vendors;}
        else{
          vendorsList = vendors.where((v) => v.type == selectedCategory).toList();}
      return CustomScrollView(
  slivers: [
    SliverAppBar(
      toolbarHeight: MediaQuery.of(context).size.height * 0.07 ,
      leading: Padding(
            padding: const EdgeInsets.only(left: 20),
            child: IconButton(onPressed: () {
             Navigator.pop(context); 
            } ,icon: Icon(Icons.arrow_back_rounded, size: 33)),
          ),
      title: Text('Vendords', style: TextStyle(fontSize: 30,fontWeight: FontWeight.bold,),),
      centerTitle: true,
      pinned: true,
      actions: [
        Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton(onPressed: () {} ,icon: Icon(Icons.search_rounded, size: 33)),
          ),
      ],
    ),
    SliverList(
      delegate: SliverChildListDelegate([
        Padding(padding: EdgeInsetsGeometry.only(left: 35),child: Text('Our Vendords', style: TextStyle(fontSize: 17,fontWeight: FontWeight.w500, color: Colors.grey[500]),)),
        SizedBox(height: 2,),
        Padding(
          padding: EdgeInsetsGeometry.only(left: 35),
          child: Text('Vendors', style: TextStyle(fontSize: 27,fontWeight: FontWeight.bold,color: Color.fromARGB(255, 120, 77, 180)),),
        ),
        SizedBox(height: 40,),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
            SizedBox(width: 25,),
            GestureDetector(onTap: () {
              setState(() {
                selectedCategory = 'all';
                clickedAll = true; 
                clickedBooks = false;
                clickedPoems = false; 
                clickedFor = false ; 
                clickedStat = false ;
              });}, child:Column(
                children: [
                  Text('All', style: TextStyle(fontSize: 21, fontWeight: clickedAll ? FontWeight.w800 : FontWeight.normal, color : clickedAll ? Colors.black : Colors.grey),),
                  clickedAll ? Container(height: 2, width: 40, decoration: BoxDecoration( color: Colors.black,borderRadius: BorderRadius.circular(100)),) : SizedBox(height: 10, width: 20,),
                ],
              ) ,),
            SizedBox(width: 30,),
            GestureDetector(onTap: () {
              setState(() {
                selectedCategory = 'books';
                clickedAll = false; 
                clickedBooks = true;
                clickedPoems = false; 
                clickedFor = false ; 
                clickedStat = false ;
              });
            },child: Column(
              children: [
                Text('Books', style: TextStyle(fontSize: 21, fontWeight: clickedBooks ? FontWeight.w800 : FontWeight.normal, color: clickedBooks ? Colors.black : Colors.grey),),
                clickedBooks ? Container(height: 2, width: 40, decoration: BoxDecoration( color: Colors.black,borderRadius: BorderRadius.circular(100)),) : SizedBox(height: 10, width: 20,),
              ],
            )),
            SizedBox(width: 30,),
            GestureDetector(onTap: () {
              setState(() {
                selectedCategory = 'poems';
                 clickedAll = false; 
                clickedBooks = false;
                clickedPoems = true; 
                clickedFor = false ; 
                clickedStat = false ;
              });
            },child: Column(
              children: [
                Text('Poems', style: TextStyle(fontSize: 21, fontWeight: clickedPoems ? FontWeight.w800 : FontWeight.normal, color : clickedPoems ? Colors.black : Colors.grey),),
                clickedPoems ? Container(height: 2, width: 40, decoration: BoxDecoration( color: Colors.black,borderRadius: BorderRadius.circular(100)),) : SizedBox(height: 10, width: 20,),
              ],
            )),
            SizedBox(width: 30,),
            GestureDetector(onTap: () {
              setState(() {
                selectedCategory = 'for_you';
                 clickedAll = false; 
                clickedBooks = false;
                clickedPoems = false; 
                clickedFor = true ; 
                clickedStat = false ;
              });
            },child: Column(
              children: [
                Text('For you', style: TextStyle(fontSize: 21, fontWeight: clickedFor ? FontWeight.w800 : FontWeight.normal, color : clickedFor ? Colors.black : Colors.grey),),
                clickedFor ? Container(height: 2, width: 40, decoration: BoxDecoration( color: Colors.black,borderRadius: BorderRadius.circular(100)),) : SizedBox(height: 10, width: 20,),
              ],
            )),
            SizedBox(width: 30,),
            GestureDetector(onTap: () {
              setState(() {
                selectedCategory = 'stationary';
                 clickedAll = false; 
                clickedBooks = false;
                clickedPoems = false; 
                clickedFor = false ; 
                clickedStat = true ;
              });
            },child: Column(
              children: [
                Text('Stationary', style: TextStyle(fontSize: 21, fontWeight: clickedStat ? FontWeight.w800 : FontWeight.normal, color : clickedStat ? Colors.black : Colors.grey),),
                clickedStat ? Container(height: 2, width: 40, decoration: BoxDecoration( color: Colors.black,borderRadius: BorderRadius.circular(100)),) : SizedBox(height: 10, width: 20,),
              ],
            )),
            SizedBox(width: 25,),
          ],),
        ),
      SizedBox(height: 20,)
      ]),
    ),
    SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 0,      // vertical spacing
          crossAxisSpacing: 0,     // horizontal spacing
          childAspectRatio: 0.73,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final vendor = vendorsList[index];
             return Align(alignment: Alignment.topCenter,child: VendorCard( vendor: vendor));
          },
          childCount: vendorsList.length,
        ),
      ),
  ],
);
    },);
  }
}

class CreateVendors extends ConsumerStatefulWidget {
  const CreateVendors({super.key});

  @override
  ConsumerState<CreateVendors> createState() => _CreateVendorsState();
}

class _CreateVendorsState extends ConsumerState<CreateVendors> {
  @override
  Widget build(BuildContext context) {
    final vendorsAsync = ref.watch(vendorControllerProvider);
    return vendorsAsync.when(
      error: (e, _) => Center(child: Text("Error: $e")),
      loading: () => const Center(child: CircularProgressIndicator()), 
      data: (vendors) {
      return ListView.separated(
        separatorBuilder: (context, index) => SizedBox(width: 15,),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index){
          final vendor = vendors[index];
           return ClipRRect(borderRadius: BorderRadius.circular(8),child: Container(
          color: const Color.fromARGB(255, 234, 232, 232),
          width: 90,
          height: 90,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Image(image: NetworkImage(vendor.coverUrl), fit: BoxFit.scaleDown,),
          ),
        ));
        },
        itemCount: (vendors.length > 6) ? 6 : vendors.length,
        );
    },);
  }
}

class Publication extends ConsumerStatefulWidget {
  const Publication({super.key});

  @override
  ConsumerState<Publication> createState() => _PublicationState();
}

class _PublicationState extends ConsumerState<Publication> {
  final controller = PageController(initialPage: 0);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
  final booksAsync = ref.watch(bookControllerProvider);
    return booksAsync.when(
      error: (e, _) => Center(child: Text("Error: $e")),
      loading: () => const Center(child: CircularProgressIndicator()), 
      data: (books) {
    return  Column(
      children: [
        Container(
          decoration: BoxDecoration(color: const Color.fromARGB(255, 234, 232, 232), borderRadius: BorderRadius.circular(15) ),
          height: 210 ,   
          child: PageView.builder(
              controller: controller,
              itemBuilder: (context, index){
          final book = books[index];
           return SpecialOffer(book: book);
        },
        itemCount: 3,
            ),
        ),
        SizedBox(height: 16,),
        SmoothPageIndicator(
          controller: controller,
          count: 3,
          effect:ScrollingDotsEffect(
            activeDotScale: 1.5,
            dotColor: Colors.grey,
            activeDotColor: Color.fromARGB(255, 120, 77, 180),
            dotHeight: 6,
            dotWidth: 6,
            spacing: 5),
        )
      ],
    );
      }
    );
  }
}

class SpecialOffer extends StatefulWidget {
  final Book book;
  const SpecialOffer({super.key, required this.book});

  @override
  State<SpecialOffer> createState() => _SpecialOfferState();
}

class _SpecialOfferState extends State<SpecialOffer> {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 40, left: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Text('Special Offer', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 25),),
            Text('Discount 25%', style: TextStyle(fontWeight: FontWeight.w400, fontSize: 20),),
            SizedBox(height: 15,),
            ElevatedButton(onPressed: (){}, style: TextButton.styleFrom(
              backgroundColor: Color.fromARGB(255, 120, 77, 180),
              padding: EdgeInsets.symmetric(vertical: 12, horizontal: 25)
            ),child: Text('Order Now',style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: Colors.white),))
          ],),
        ),
        ClipRRect(borderRadius: BorderRadius.circular(8),child: Image(image: NetworkImage(widget.book.coverUrl), height: 210 , width: 150 , fit: BoxFit.fill,)),
      ],
    );
  }
}

class BooksCategory extends ConsumerStatefulWidget {
  const BooksCategory({super.key,});

  @override
  ConsumerState<BooksCategory> createState() => _BooksCategoryState();
}

class _BooksCategoryState extends ConsumerState<BooksCategory> {
  String selectedCategory = 'all';
  bool clickedAll = true; 
  bool clickedThriller = false;
  bool clickedSelf = false; 
  bool clickedScience = false ;
  bool clickedPoems = false ;
  bool clickedRomance = false ;
  bool clickedFantasy = false ;
  bool clickedHistoric = false ;
  
  @override
  Widget build(BuildContext context) {
    final booksAsync = ref.watch(bookControllerProvider);
    final vendorsAsync = ref.read(vendorControllerProvider);
    return vendorsAsync.when(
    data: (vendors) {
    return booksAsync.when(
      data: (books) {
       List<Book> booksList = [] ;
        if (selectedCategory == "all") { 
          booksList = books;}
        else{
          booksList = books.where((v) => v.category == selectedCategory).toList();}
      return Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
        toolbarHeight: MediaQuery.of(context).size.height * 0.07 ,
        leading: Padding(
              padding: const EdgeInsets.only(left: 20),
              child: IconButton(onPressed: () { 
                Navigator.push(
                        // ignore: duplicate_ignore
                        // ignore: use_build_context_synchronously
                        context,
                        MaterialPageRoute<void>(
                        builder: (context) => SearchBar(),
                        ),);
              } ,icon: Icon(Icons.search_rounded, size: 33)),
            ),
        title: Text('Category', style: TextStyle(fontSize: 30,fontWeight: FontWeight.bold,),),
        centerTitle: true,
        pinned: true,
        actions: [
          Padding(
              padding: const EdgeInsets.only(right: 10),
              child: IconButton(onPressed: () {} ,icon: Icon(Icons.notifications_active_outlined, size: 33)),
            ),
        ],
            ),
            SliverList(
        delegate: SliverChildListDelegate([
          SizedBox(height: 5,),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
              SizedBox(width: 25,),
              GestureDetector(onTap: () {
                setState(() {
                  selectedCategory = 'all';
                  clickedAll = true; 
                  clickedThriller = false;
                  clickedSelf = false; 
                  clickedScience = false ;
                  clickedPoems = false ;
                  clickedRomance = false ;
                  clickedFantasy = false ;
                  clickedHistoric = false ;
                });}, child:Column(
                  children: [
                    Text('All', style: TextStyle(fontSize: 21, fontWeight: clickedAll ? FontWeight.w800 : FontWeight.normal, color : clickedAll ? Colors.black : Colors.grey),),
                    clickedAll ? Container(height: 2, width: 40, decoration: BoxDecoration( color: Colors.black,borderRadius: BorderRadius.circular(100)),) : SizedBox(height: 10, width: 20,),
                  ],
                ) ,),
              SizedBox(width: 30,),
              GestureDetector(onTap: () {
                setState(() {
                  selectedCategory = 'thriller';
                  clickedAll = false; 
                  clickedThriller = true;
                  clickedSelf = false; 
                  clickedScience = false ;
                  clickedPoems = false ;
                  clickedRomance = false ;
                  clickedFantasy = false ;
                  clickedHistoric = false ;
                });
              },child: Column(
                children: [
                  Text('Thriller', style: TextStyle(fontSize: 21, fontWeight: clickedThriller ? FontWeight.w800 : FontWeight.normal, color: clickedThriller ? Colors.black : Colors.grey),),
                  clickedThriller ? Container(height: 2, width: 40, decoration: BoxDecoration( color: Colors.black,borderRadius: BorderRadius.circular(100)),) : SizedBox(height: 10, width: 20,),
                ],
              )),
              SizedBox(width: 30,),
              GestureDetector(onTap: () {
                setState(() {
                  selectedCategory = 'self_love';
                  clickedAll = false; 
                  clickedThriller = false;
                  clickedSelf = true; 
                  clickedScience = false ;
                  clickedPoems = false ;
                  clickedRomance = false ;
                  clickedFantasy = false ;
                  clickedHistoric = false ;
                });
              },child: Column(
                children: [
                  Text('Self love', style: TextStyle(fontSize: 21, fontWeight: clickedSelf ? FontWeight.w800 : FontWeight.normal, color : clickedSelf ? Colors.black : Colors.grey),),
                  clickedSelf ? Container(height: 2, width: 40, decoration: BoxDecoration( color: Colors.black,borderRadius: BorderRadius.circular(100)),) : SizedBox(height: 10, width: 20,),
                ],
              )),
              SizedBox(width: 30,),
              GestureDetector(onTap: () {
                setState(() {
                  selectedCategory = 'science';
                  clickedAll = false; 
                  clickedThriller = false;
                  clickedSelf = false; 
                  clickedScience = true ;
                  clickedPoems = false ;
                  clickedRomance = false ;
                  clickedFantasy = false ;
                  clickedHistoric = false ;
                });
              },child: Column(
                children: [
                  Text('Science', style: TextStyle(fontSize: 21, fontWeight: clickedScience ? FontWeight.w800 : FontWeight.normal, color : clickedScience ? Colors.black : Colors.grey),),
                  clickedScience ? Container(height: 2, width: 40, decoration: BoxDecoration( color: Colors.black,borderRadius: BorderRadius.circular(100)),) : SizedBox(height: 10, width: 20,),
                ],
              )),
              SizedBox(width: 30,),
              GestureDetector(onTap: () {
                setState(() {
                  selectedCategory = 'poems';
                  clickedAll = false; 
                  clickedThriller = false;
                  clickedSelf = false; 
                  clickedScience = false ;
                  clickedPoems = true ;
                  clickedRomance = false ;
                  clickedFantasy = false ;
                  clickedHistoric = false ;
                });
              },child: Column(
                children: [
                  Text('Poems', style: TextStyle(fontSize: 21, fontWeight: clickedPoems ? FontWeight.w800 : FontWeight.normal, color : clickedPoems ? Colors.black : Colors.grey),),
                  clickedPoems ? Container(height: 2, width: 40, decoration: BoxDecoration( color: Colors.black,borderRadius: BorderRadius.circular(100)),) : SizedBox(height: 10, width: 20,),
                ],
              )),
              SizedBox(width: 30,),
              GestureDetector(onTap: () {
                setState(() {
                  selectedCategory = 'romance';
                  clickedAll = false; 
                  clickedThriller = false;
                  clickedSelf = false; 
                  clickedScience = false ;
                  clickedPoems = false ;
                  clickedRomance = true ;
                  clickedFantasy = false ;
                  clickedHistoric = false ;
                });
              },child: Column(
                children: [
                  Text('Romance', style: TextStyle(fontSize: 21, fontWeight: clickedRomance ? FontWeight.w800 : FontWeight.normal, color : clickedRomance ? Colors.black : Colors.grey),),
                  clickedRomance ? Container(height: 2, width: 40, decoration: BoxDecoration( color: Colors.black,borderRadius: BorderRadius.circular(100)),) : SizedBox(height: 10, width: 20,),
                ],
              )),
              SizedBox(width: 30,),
              GestureDetector(onTap: () {
                setState(() {
                  selectedCategory = 'fantasy';
                  clickedAll = false; 
                  clickedThriller = false;
                  clickedSelf = false; 
                  clickedScience = false ;
                  clickedPoems = false ;
                  clickedRomance = false ;
                  clickedFantasy = true ;
                  clickedHistoric = false ;
                });
              },child: Column(
                children: [
                  Text('Fantasy', style: TextStyle(fontSize: 21, fontWeight: clickedFantasy ? FontWeight.w800 : FontWeight.normal, color : clickedFantasy ? Colors.black : Colors.grey),),
                  clickedFantasy ? Container(height: 2, width: 40, decoration: BoxDecoration( color: Colors.black,borderRadius: BorderRadius.circular(100)),) : SizedBox(height: 10, width: 20,),
                ],
              )),
              SizedBox(width: 30,),
              GestureDetector(onTap: () {
                setState(() {
                  selectedCategory = 'historic';
                  clickedAll = false; 
                  clickedThriller = false;
                  clickedSelf = false; 
                  clickedScience = false ;
                  clickedPoems = false ;
                  clickedRomance = false ;
                  clickedFantasy = false ;
                  clickedHistoric = true ;
                });
              },child: Column(
                children: [
                  Text('Historic', style: TextStyle(fontSize: 21, fontWeight: clickedHistoric ? FontWeight.w800 : FontWeight.normal, color : clickedScience ? Colors.black : Colors.grey),),
                  clickedScience ? Container(height: 2, width: 40, decoration: BoxDecoration( color: Colors.black,borderRadius: BorderRadius.circular(100)),) : SizedBox(height: 10, width: 20,),
                ],
              )),
              SizedBox(width: 25,),
            ],),
          ),
        SizedBox(height: 20,)
        ]),
            ),
            booksList.isEmpty 
            ? SliverFillRemaining(hasScrollBody: false,child: Center(child: Text('No books available', style: TextStyle(color: Colors.grey[500]),)))
            : SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 0,      // vertical spacing
            crossAxisSpacing: 0,     // horizontal spacing
            childAspectRatio: 0.66,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final book = booksList[index];
               return Align(alignment: Alignment.topCenter,child: BookCardView(book: book, vendors: vendors));
            },
            childCount: booksList.length,
          ),
        ),
          ],
        ),);
           },
      loading: () => const CircularProgressIndicator(),
      error: (e, _) => Text("Erreur books: $e"),
    );
  },
  loading: () => const CircularProgressIndicator(),
  error: (e, _) => Text("Erreur vendors: $e"),
);
  }
}

class BottomNavigation extends StatefulWidget {
  const BottomNavigation({super.key});

  @override
  State<BottomNavigation> createState() => _BottomNavigationState();
}

class _BottomNavigationState extends State<BottomNavigation> {
  final List<Widget> pages = [
    const HomePage(),
    const BooksCategory(),
    const WishlistBook(),
    const Profile(),
  ];
  int currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.category_rounded), label: 'Category'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: "Wishlist"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        showUnselectedLabels: true,
        currentIndex: currentIndex,
        unselectedItemColor: Color.fromARGB(255, 72, 72, 72),
        selectedItemColor: Color.fromARGB(255, 120, 77, 180),
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),
    );
  }
}

class FavoriteBook extends StatefulWidget {
  final Book book;
  const FavoriteBook({super.key, required this.book});

  @override
  State<FavoriteBook> createState() => _FavoriteBookState();
}

class _FavoriteBookState extends State<FavoriteBook> {
  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxWidth: 110),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                  ClipRRect(borderRadius: BorderRadius.circular(8),child: Image(image: NetworkImage(widget.book.coverUrl), height: 75 , width: 75 , fit: BoxFit.fill,)),
                  SizedBox(width: 20,),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    SizedBox(width: 155,child: Text(widget.book.title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 21),)),
                    SizedBox(height: 4,),
                    Text('\$${widget.book.price.toString()}', style: TextStyle(fontWeight: FontWeight.w600, color: Color.fromARGB(255, 120, 77, 180), fontSize: 16.5 ),),
                  ],)      
                ],),
                HeartIcon(bookId: widget.book.id),
              ],
            ),
          ),
          Container(height: 1.3, width: double.infinity, color: const Color.fromARGB(255, 218, 218, 218),)
        ],
      ),
    );
  }
}

class WishlistBook extends ConsumerStatefulWidget {
  const WishlistBook({super.key});

  @override
  ConsumerState<WishlistBook> createState() => _WishlistBookState();
}

class _WishlistBookState extends ConsumerState<WishlistBook> {
  @override
  Widget build(BuildContext context) {
    final wishAsync = ref.watch(wishlistControllerProvider);
    final bookAsync = ref.watch(bookControllerProvider);
    return wishAsync.when(
      error: (e, _) => Scaffold(body: Center(child: Text("Error: $e"))), 
      loading: () => Scaffold(body: const Center(child: CircularProgressIndicator())),
      data: (wishlist) {
        return bookAsync.when(data: (books) {
          return Scaffold(
           appBar: AppBar(
        toolbarHeight: MediaQuery.of(context).size.height * 0.07 ,
        title: Text('Wishlist', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),),
        centerTitle: true,
          leading: Padding(
            padding: const EdgeInsets.only(left: 20),
            child: IconButton(onPressed: () {
            } ,icon: IconButton(onPressed: () {
            } ,icon: Icon(Icons.arrow_back_rounded, size: 33)),),
          ),
        ),
          body: ListView.builder(
        itemBuilder: (context, index){
          final wishbook = wishlist[index];
          final Book book = books.singleWhere((item) => item.id == wishbook.bookId,);   
           return FavoriteBook(book: book);
        },
        itemCount: wishlist.length,
        )
        );
        },
         error: (e,_) => Center(child: Text("Error: $e")) , 
         loading: () =>  Center(child: CircularProgressIndicator()));

      });
  }
}

class Profile extends ConsumerStatefulWidget {
  const Profile({super.key});

  @override
  ConsumerState<Profile> createState() => _ProfileState();
}

class _ProfileState extends ConsumerState<Profile> {
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final profileAsync = ref.watch(profileControllerProvider);
    return profileAsync.when(
     error: (e, _) => Scaffold(body: Center(child: Text("Error: $e"))),
      loading: () => Scaffold(body: const Center(child: CircularProgressIndicator())), 
     data: (profile) {
      return Scaffold(
      appBar: AppBar(toolbarHeight: MediaQuery.of(context).size.height * 0.07 ,
        title: Text('Profile', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),),
        centerTitle: true,
          ),
          body: ListView(
            children: [
              Divider(height: 10,color: const Color.fromARGB(255, 221, 221, 221),),
              Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 20, left: 25, right: 25),
                child: Row(children: [
                  CircleAvatar(radius: 30,child: ClipOval(child: Image.network(profile.profilePicUrl, fit: BoxFit.cover, width: 60, height: 60,)),),
                  SizedBox(width: 15,),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user!.userMetadata!['display_name'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 23),),
                      Text(user.email!, style: TextStyle(color: Colors.grey[500], fontSize: 18),)
                    ],
                  )
                ],),
              ),
              Divider(height: 10,color: const Color.fromARGB(255, 221, 221, 221)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(backgroundColor: const Color.fromARGB(255, 239, 239, 239),radius: 23,child: Icon(Icons.person, size: 32,),),
                        SizedBox(width: 17,),
                        Text('My Account', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),),
                      ],
                    ),
                    IconButton(onPressed: (){
                      Navigator.push(
                        // ignore: duplicate_ignore
                        // ignore: use_build_context_synchronously
                        context,
                        MaterialPageRoute<void>(
                        builder: (context) => MyAccount(),
                        ),);
                    }, icon: Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey[500],))
                  ],
                ),
              ),
              SizedBox(height: 8,),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(backgroundColor: const Color.fromARGB(255, 239, 239, 239),radius: 23,child: Icon(Icons.location_on, size: 32,),),
                        SizedBox(width: 17,),
                        Text('Adress', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),),
                      ],
                    ),
                    IconButton(onPressed: (){}, icon: Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey[500],))
                  ],
                ),
              ),
              SizedBox(height: 8,),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(backgroundColor: const Color.fromARGB(255, 239, 239, 239),radius: 23,child: Icon(Icons.local_fire_department, size: 32,),),
                        SizedBox(width: 17,),
                        Text('Offers and Promos', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),),
                      ],
                    ),
                    IconButton(onPressed: (){}, icon: Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey[500],))
                  ],
                ),
              ),
              SizedBox(height: 8,),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(backgroundColor: const Color.fromARGB(255, 239, 239, 239),radius: 23,child: Icon(Icons.article_rounded, size: 31,),),
                        SizedBox(width: 17,),
                        Text('Order History', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),),
                      ],
                    ),
                    IconButton(onPressed: (){}, icon: Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey[500],))
                  ],
                ),
              ),
              SizedBox(height: 8,),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(backgroundColor: const Color.fromARGB(255, 239, 239, 239),radius: 23,child: Icon(Icons.chat_rounded, size: 28,),),
                        SizedBox(width: 17,),
                        Text('Help Center', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),),
                      ],
                    ),
                    IconButton(onPressed: (){}, icon: Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey[500],))
                  ],
                ),
              ),
              SizedBox(height: 50,),
              ElevatedButton(onPressed: () async{
              showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (BuildContext context) {
            return Container(
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 248, 248, 248),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(50),
                  topRight: Radius.circular(50),
                ),
              ),
              height: MediaQuery.of(context).size.height * 0.3,
              width: double.infinity, // Set your desired height
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: 
               Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
            child: Container(
                constraints: BoxConstraints(maxWidth: 70),
                width: 70,
                height: 5,
                 decoration: BoxDecoration(
                 color: const Color.fromARGB(255, 211, 211, 211),
                 borderRadius: BorderRadius.circular(10),
                ),
               ),
          ),
          SizedBox(height: 25,),
          Text('Logout', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),),
          SizedBox(height: 15,),
          Text('Are you sure you want to logout ? ', style: TextStyle(fontSize: 20),),
          SizedBox(height: 10,),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(onPressed: () async {
              await logOut();
                        Navigator.pushReplacement(
                        // ignore: duplicate_ignore
                        // ignore: use_build_context_synchronously
                        context,
                        MaterialPageRoute<void>(
                        builder: (context) => const SignupPage(),
                        ),
                      );
            },style: TextButton.styleFrom(backgroundColor: Color.fromARGB(255, 120, 77, 180)),child: Text('Logout', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),)),
          )
                ],
               )
              ),
            );
          },
        );
                    },style: TextButton.styleFrom(backgroundColor: const Color.fromARGB(255, 253, 194, 190)),child: Text('Logout', style: TextStyle(color: const Color.fromARGB(255, 247, 25, 9), fontSize: 18, fontWeight: FontWeight.bold),))
            ],
          ),
    );
    },);
  }
}

class MyAccount extends ConsumerStatefulWidget {
  const MyAccount({super.key});

  @override
  ConsumerState<MyAccount> createState() => _MyAccountState();
}

class _MyAccountState extends ConsumerState<MyAccount> {
 late TextEditingController emailController ;
  TextEditingController passwordController = TextEditingController();
  late TextEditingController nameController;
  late File? image;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    nameController = TextEditingController(text: user!.userMetadata!['display_name']);
    emailController = TextEditingController(text: user.email);
    final profileAsync = ref.watch(profileControllerProvider);
    return profileAsync.when(data: 
    (profile){
      return Scaffold(
      resizeToAvoidBottomInset: false, 
      appBar: AppBar(
        toolbarHeight: MediaQuery.of(context).size.height * 0.07 ,
        title: Text('My Account', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),),
        centerTitle: true,
          leading: Padding(
            padding: const EdgeInsets.only(left: 20),
            child: IconButton(onPressed: () {
              Navigator.pop(context);
            } ,icon: Icon(Icons.arrow_back_rounded, size: 33)),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
          child: ListView(
            children: [
              CircleAvatar(radius: 60,child: ClipOval(child: Image.network(profile.profilePicUrl, fit: BoxFit.cover, width: 120, height: 120,)),),
              SizedBox(height: 15,),
              GestureDetector(onTap: () async {
                final response = await pickImage(ref, context);
                if (response != null) {
                 setState(() {
                  image = response;
                }); 
                }
                
              },child: Center(child: Text('Change Picture', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20, color: Color.fromARGB(255, 120, 77, 180)),))),
              SizedBox(height: 40,),
              Text('Name', 
              style: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold),),
              SizedBox(height: 8,),
              TextField(
                controller: nameController,
                style: TextStyle(
                 fontSize: 20, 
                 fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                 hintText: 'Your name', 
                 filled: true, 
                 fillColor: const Color.fromARGB(255, 239, 239, 239) ,
                 hintStyle: TextStyle(
                  color: Colors.grey[400], 
                  fontSize: 20, 
                  fontWeight: FontWeight.normal), 
                  focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10), 
                  borderSide: BorderSide.none,),
                  enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10), 
                  borderSide: BorderSide.none,), 
                contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 13)
                ),
                ),
                SizedBox(height: 25,),
              Text('Email', 
              style: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold),),
              SizedBox(height: 8,),
              EnterEmail(controller: emailController,),
                SizedBox(height: 25,),
              Text('Password', 
              style: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold),),
                SizedBox(height: 8,),
                Entermdp(controller: passwordController,),
                SizedBox(height: 60,),
                ElevatedButton(onPressed: () async {
                  try {
                     if (emailController.text != user.email) {
                   await newEmail(emailController.text);
                  }
                  if (nameController.text != user.userMetadata!["display_name"]) {
                   await newName(nameController.text);
                  }
                  if (image != null) {
                   // ignore: use_build_context_synchronously
                   await ref.read(profileControllerProvider.notifier).updateProfile(image!, context);
                  }
                  if (passwordController.text.isNotEmpty) {
                    await newPassword(passwordController.text);
                  }
                  ScaffoldMessenger.of(
                // ignore: use_build_context_synchronously
                context,
            ).showSnackBar(SnackBar(content: Text('Changes saved successfully')));
                  // ignore: use_build_context_synchronously
                  Navigator.pop(context);
                  } catch (e) {
                    // ignore: use_build_context_synchronously
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $e')),
                      ); 
                  }
                }, style: TextButton.styleFrom(
          backgroundColor: Color.fromARGB(255, 120, 77, 180) ,
          padding: EdgeInsets.symmetric(vertical: 13 )),
          child: Text('Save changes', 
            style: TextStyle(
              fontWeight: FontWeight.bold, 
              fontSize: 18, 
              color: Colors.white),
            )),
                SizedBox(height: 27,),
            ],
          ),
        ) ,
    );
    }, 
    error: (e, _) => Scaffold(body: Center(child: Text("Error: $e"))), 
      loading: () => Scaffold(body: const Center(child: CircularProgressIndicator())),);
  }
}

class SearchBar extends StatefulWidget {
  const SearchBar({super.key});

  @override
  State<SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<SearchBar> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: MediaQuery.of(context).size.height * 0.07 ,
        title: Text('Search', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),),
        centerTitle: true,
          leading: Padding(
            padding: const EdgeInsets.only(left: 20),
            child: IconButton(onPressed: () {
            Navigator.pop(context);
            } ,icon: Icon(Icons.arrow_back_rounded, size: 33)),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
          child: ListView(
            children: [
              TextField(
      style: TextStyle(
        fontSize: 20, 
        fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.search, size: 30,),
        prefixIconColor: Colors.grey[400],
        hintText: ' Search', 
        filled: true, 
        fillColor: const Color.fromARGB(255, 239, 239, 239) ,
        hintStyle: TextStyle(
          color: Colors.grey[400], 
          fontSize: 25, 
          fontWeight: FontWeight.normal), 
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10), 
          borderSide: BorderSide.none,),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10), 
          borderSide: BorderSide(color: const Color.fromARGB(255, 192, 192, 192)), ),
        contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 15)
        ),
        ),
        SizedBox(height: 40,),
        Text('Recent Searches', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold) ,),
        SizedBox(height: 20,),
        Text(' Un automne pour te pardonner', style: TextStyle(fontSize: 20, color: Colors.grey[500]),),
        SizedBox(height: 20,),
        Divider(height: 10, color: Colors.grey[200],),
        SizedBox(height: 20,),
        Text(' 1991', style: TextStyle(fontSize: 20, color: Colors.grey[500]),),
            ],
          ),
        )
    );
  }
}