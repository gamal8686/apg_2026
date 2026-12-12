
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddStorageLocationView extends StatefulWidget {
  final String productId;

  const AddStorageLocationView({
    super.key,
    required this.productId,
  });

  @override
  State<AddStorageLocationView> createState() =>
      _AddStorageLocationViewState();
}

class _AddStorageLocationViewState
    extends State<AddStorageLocationView> {
  static const Color primary = Color(0xff5A3A22);
  static const Color gold = Color(0xffC49A55);
  static const Color background = Color(0xffF5F3F0);

  final supabase = Supabase.instance.client;
  final descriptionController = TextEditingController();

  List<Map<String, dynamic>> locations = [];

  int? selectedLocationId;

  bool isLoadingLocations = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    getLocations();
  }

  Future<void> getLocations() async {
    try {
      final response = await supabase
          .from('storage_locations')
          .select('id, name')
          .order('id');

      if (!mounted) return;

      setState(() {
        locations = List<Map<String, dynamic>>.from(response);
        isLoadingLocations = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoadingLocations = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في تحميل أماكن التخزين: $e'),
        ),
      );
    }
  }

  Future<void> saveLocation() async {
    if (selectedLocationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('من فضلك اختر مكان التخزين'),
        ),
      );
      return;
    }

    final description = descriptionController.text.trim();

    setState(() => isSaving = true);

    try {
      await supabase.from('product_storage').insert({
        'product_id': widget.productId,
        'location_id': selectedLocationId,
        'note': description.isEmpty ? null : description,
      });

      if (!mounted) return;

      // الرجوع لصفحة تفاصيل المنتج وإرسال نتيجة نجاح الحفظ.
      Navigator.pop(context, true);
    } on PostgrestException catch (e) {
      if (!mounted) return;

      final message = e.code == '23505'
          ? 'المنتج مرتبط بمكان التخزين ده بالفعل'
          : 'تعذر الحفظ: ${e.message}';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }

  InputDecoration fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 13.sp,
      ),
      filled: true,
      fillColor: background,
      contentPadding: EdgeInsets.symmetric(
        horizontal: 13.w,
        vertical: 13.h,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11.r),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget fieldTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 14.sp,
        fontWeight: FontWeight.w800,
        color: primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'إضافة مكان تخزين',
          style: TextStyle(
            color: primary,
            fontFamily: 'Cairo',
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(16.r),
        children: [
          Container(
            padding: EdgeInsets.all(18.r),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: gold.withValues(alpha: .35),
              ),
              boxShadow: [
                BoxShadow(
                  color: primary.withValues(alpha: .06),
                  blurRadius: 7,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                fieldTitle('اسم مكان التخزين'),
                SizedBox(height: 9.h),

                if (isLoadingLocations)
                  const Center(
                    child: CircularProgressIndicator(),
                  )
                else if (locations.isEmpty)
                  Text(
                    'لا توجد أماكن تخزين مسجلة',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      color: Colors.grey.shade600,
                    ),
                  )
                else
                  DropdownButtonFormField<int>(
                    value: selectedLocationId,
                    isExpanded: true,
                    decoration: fieldDecoration(
                      'اختر مكان التخزين',
                    ),
                    hint: Text(
                      'اختر مكان التخزين',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13.sp,
                      ),
                    ),
                    items: locations.map((location) {
                      return DropdownMenuItem<int>(
                        value: location['id'] as int,
                        child: Text(
                          location['name'].toString(),
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13.sp,
                            color: primary,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: isSaving
                        ? null
                        : (value) {
                      setState(() {
                        selectedLocationId = value;
                      });
                    },
                  ),

                SizedBox(height: 22.h),

                fieldTitle('الوصف أو الملاحظات (اختياري)'),
                SizedBox(height: 9.h),

                TextField(
                  controller: descriptionController,
                  textDirection: TextDirection.rtl,
                  maxLines: 4,
                  enabled: !isSaving,
                  decoration: fieldDecoration(
                    'مثال: 20 بالتة أو صفين...',
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 25.h),

          SizedBox(
            height: 52.h,
            child: ElevatedButton(
              onPressed:
              isSaving || isLoadingLocations || locations.isEmpty
                  ? null
                  : saveLocation,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                primary.withValues(alpha: .5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: isSaving
                  ? const CircularProgressIndicator(
                color: Colors.white,
              )
                  : Text(
                'حفظ مكان التخزين',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
