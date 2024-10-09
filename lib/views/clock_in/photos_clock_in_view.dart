import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:tsm/tools.dart';

class PhotosClockInView extends StatefulWidget {
  static const String routeName = "PhotosClockInView";

  const PhotosClockInView({super.key});

  @override
  State<PhotosClockInView> createState() => _PhotosClockInViewState();
}

class _PhotosClockInViewState extends State<PhotosClockInView> {
  XFile? photoFile;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          S.current.Take_photos_and_check_in,
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: EdgeInsets.only(
                  top: 9.w, bottom: 17.w, left: 21.w, right: 21.w),
              child: Text(
                S.current.Take_photo_tips,
                style: TextStyle(fontSize: 12.sp, color: Color(0xff939393)),
              ),
            ),
            Container(
              margin: EdgeInsets.only(left: 8.w, right: 8.w),
              height: 500.w,
              width: 360.w,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                  color: const Color(0xffF0F0F0),
                  borderRadius: BorderRadius.circular(8.w)),
              child: photoFile != null
                  ? Image.file(File(photoFile!.path), fit: BoxFit.fill)
                  : const SizedBox(),
            ),
            GestureDetector(
              onTap: photoFile == null ? () => takePhoto() : upload(),
              child: Container(
                margin: EdgeInsets.symmetric(vertical: 34.w),
                alignment: Alignment.center,
                child: Container(
                  height: 94.w,
                  width: 94.w,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                      shape: BoxShape.circle, color: Color(0xffD9D9D9)),
                  child: Text(
                    photoFile != null ? S.current.Upload : S.current.Take_photo,
                    style:
                        TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  takePhoto() async {
    photoFile = await ImagePicker().pickImage(source: ImageSource.camera);
    setState(() {});
  }

  upload() {}
}
