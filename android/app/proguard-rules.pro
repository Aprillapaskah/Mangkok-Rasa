## Flutter & Firebase
-keep class io.flutter.** { *; }
-keep class com.google.firebase.** { *; }

## OkHttp (dipakai oleh cached_network_image dan http package)
-dontwarn okhttp3.**
-dontwarn okio.**
-keep class okhttp3.** { *; }
-keep interface okhttp3.** { *; }
-keep class okio.** { *; }

## Glide (dipakai cached_network_image di Android)
-keep public class * implements com.bumptech.glide.module.GlideModule
-keep class * extends com.bumptech.glide.module.AppGlideModule { <init>(...); }
-keep public enum com.bumptech.glide.load.ImageHeaderParser$** {
  **[] $VALUES;
  public *;
}
