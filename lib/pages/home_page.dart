
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:twitter_clone/components/my_alert_box.dart';
import 'package:twitter_clone/components/my_drawer.dart';
import 'package:twitter_clone/components/my_post_tile.dart';
import 'package:twitter_clone/helper/navigate.dart';
import 'package:twitter_clone/models/post.dart';
import 'package:twitter_clone/models/user_profile.dart';
import 'package:twitter_clone/services/database/database_provider.dart';


class HomePage extends StatefulWidget {


  HomePage({Key? key,}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  late final _databaseProvider = Provider.of<DatabaseProvider>(context, listen: false); 
  late final _databaseProviderListener = Provider.of<DatabaseProvider>(context); 
  final _auth = FirebaseAuth.instance;

  TextEditingController messageController = TextEditingController();
  bool _isLoading = true;

 

  Future<void> loadAllPost() async {
    await _databaseProvider.loadAllPost();
    setState(() {
      _isLoading=false;
    });
    
  }

  void openMessageInputBox(){
    showDialog(context: context, barrierDismissible: false,builder: (context){

          return MyAlertBox(
           pressed: () async {

            setState(() {
              _isLoading=true;
            });

            await postMessage(messageController.text);
            
            await loadAllPost();
            messageController.clear();
           },
           textController: messageController,
           hintText: "What's on your mind?",
           pressedText: "post",
          );
        });
    }

  Future<void> postMessage(String message) async{
      await _databaseProvider.postMessage(message);
  }  

   @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadAllPost();
  }

  void myModalBottomSheet(Post post){
  bool isOwnPost = post.uId == _auth.currentUser!.uid;
  showModalBottomSheet(context: context, builder: (context){
              return SafeArea(
                child: Wrap(
                  children: [

                    if(isOwnPost)
                    ListTile(
                      onTap: () async {
                        Navigator.pop(context);
                        await _databaseProvider.deletePost(post.id);
                        await _databaseProvider.loadAllPost();
                      },
                      leading: Icon(Icons.delete,),
                      title: Text("Delete",style: TextStyle( fontWeight: FontWeight.bold, fontSize: 17),),
                    )

                    else...[

                    ListTile(
                      onTap: (){
                        Navigator.pop(context);
                      },
                      leading: GestureDetector(child: Icon(Icons.flag,), 
                      ),
                      title: Text("Report",style: TextStyle( fontWeight: FontWeight.bold, fontSize: 17),),
                    ),

                    ListTile(
                      onTap: (){
                        Navigator.pop(context);
                      },
                      title: Text("Block",style: TextStyle( fontWeight: FontWeight.bold, fontSize: 17),),
                      leading: Icon(Icons.block,),
                    ),
                  ],
                    
                    ListTile(
                      onTap: (){
                        Navigator.pop(context);
                      },
                      title: Text("Cancel",style: TextStyle( fontWeight: FontWeight.bold, fontSize: 17),),
                      leading: GestureDetector(child: Icon(Icons.close,), 
                      ),
                    )
                  ],
                ),
              );
            });
}

  @override
  Widget build(BuildContext context) {
    return  DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        drawer: MyDrawer(),
        appBar: AppBar(
          title: Text('H O M E', style: TextStyle(fontSize: 25),),
          foregroundColor: Theme.of(context).colorScheme.primary,
          centerTitle: true,
          bottom: TabBar(
            padding: EdgeInsets.only(bottom: 20),
            dividerColor: Colors.transparent,
            unselectedLabelColor: Theme.of(context).colorScheme.primary,
            labelColor: Theme.of(context).colorScheme.inversePrimary,
            indicatorColor: Theme.of(context).colorScheme.secondary,
            tabs: [
              Tab(text: "for you",),
              Tab(text: "following",),
            ]),
        ),
        floatingActionButton: FloatingActionButton(onPressed: (){
          openMessageInputBox();
        },child: Icon(Icons.add),),
      
        body: TabBarView(children: [
          _listAllPost(_databaseProviderListener.allPost),
           _listAllPost(_databaseProviderListener.followPost),

        ]),
      ),
    );
  }



  Widget _listAllPost(List<Post> posts){
    return _isLoading?Center(
  child: Container(
    child: CircularProgressIndicator(),))
    :(posts.isEmpty?Center(
      child: Text("Nothing here...",style: TextStyle(fontSize: 20,color: Theme.of(context).colorScheme.primary),),
    ):Container(
      margin: EdgeInsets.only(left: 10,right: 10),
      child: ListView.builder(
        itemCount: posts.length,
        itemBuilder: (context,index){
        Post post = posts[index];
        return MyPostTile(post: post, userTapped: (){
          return goUserPage(context, post.uId);
        },
        postTapped: (){
          return goPostPage(context, post);
        },
        );
      }),
    ));

  }

}
