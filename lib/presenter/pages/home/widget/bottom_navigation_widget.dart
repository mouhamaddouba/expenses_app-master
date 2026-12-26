import 'package:expenses_app/core/helper/shared_prefrences.dart';
import 'package:expenses_app/core/settings.dart';
import 'package:expenses_app/presenter/blocs/authentication/auth/authentication_bloc.dart';
import 'package:expenses_app/presenter/pages/home/widget/profile_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BottomNavigationWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authBloc = BlocProvider.of<AuthenticationBloc>(context);
    return SizedBox(
      height: (71 / 760) * MediaQuery.of(context).size.height,
      child: BottomAppBar(
        shape: CircularNotchedRectangle(),
        color: Colors.white,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: (20 / 360) * MediaQuery.of(context).size.width,
                vertical: (15 / 760) * MediaQuery.of(context).size.height),
            child: ProfileImageWidget(
              onProfileTab: () async {
                authBloc.add(LoggedOut());
              },
            ),
          ),
        ),
      ),
    );
  }
}
