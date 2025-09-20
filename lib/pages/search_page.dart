import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:twitter_clone/components/my_follow_tile.dart';
import 'package:twitter_clone/helper/navigate.dart';
import 'package:twitter_clone/services/database/database_provider.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {


  final _searchController = TextEditingController();

  late final _databaseProvider = Provider.of<DatabaseProvider>(
    context,
    listen: false,
  );

  late final _databaseProviderListener = Provider.of<DatabaseProvider>(context);

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _databaseProvider.setSearchResults();
  }

  @override
  Widget build(BuildContext context) {

  
    


    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: "search",
            hintStyle: TextStyle(
              color: Theme.of(context).colorScheme.primary
            ),
            border: InputBorder.none,
          ),
          onChanged: (value)  {
            if(value.isNotEmpty){
               _databaseProvider.loadSearchResults(value);
            }else{
               _databaseProvider.setSearchResults();
            }
          },
        ),
      ),
      body: _databaseProviderListener.searchResults.isEmpty?
      Container(
        child: Center(
          child : Text("No users found"),
        ),
      ):
      ListView.builder(
        itemCount: _databaseProviderListener.searchResults.length,
        itemBuilder: (context,index){
        final user = _databaseProviderListener.searchResults[index];
        return MyFollowTile(user: user, onTap: () {
          goUserPage(context, user.uId);
        });
      }),
    );
  }
}