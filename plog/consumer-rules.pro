# Consumer ProGuard/R8 rules for RxLogs (com.blackbox.plog).
# These are packaged into the AAR as proguard.txt and applied automatically
# to any app that depends on RxLogs and enables minification.
#
# RxLogs depends on its own class/field names at runtime:
#  - LogsConfig is persisted/restored as JSON via Gson.
#  - ELK models (elk/models/**) are serialized via Gson with @SerializedName.
#  - Redactor discovers @Sensitive fields via reflection.

-keepattributes Signature, *Annotation*, InnerClasses, EnclosingMethod
-keep class com.blackbox.plog.** { *; }
-keep @interface com.blackbox.plog.** { *; }
