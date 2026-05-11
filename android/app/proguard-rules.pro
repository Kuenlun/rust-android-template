# App-specific R8 rules. UniFFI + JNA rules already come through :core's
# consumer-rules.pro, so we only add Compose-tooling overrides here.

# Compose previews used during instrumentation tests
-keep class androidx.compose.ui.tooling.preview.PreviewParameterProvider { *; }
