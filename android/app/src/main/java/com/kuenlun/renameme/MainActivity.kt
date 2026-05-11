package com.kuenlun.renameme

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import com.kuenlun.renameme.ui.theme.RenamemeTheme
import uniffi.renameme.fibonacci
import uniffi.renameme.greet

class MainActivity : ComponentActivity() {
  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    enableEdgeToEdge()
    setContent { RenamemeTheme { HelloRustScreen() } }
  }
}

@Composable
fun HelloRustScreen() {
  var name by remember { mutableStateOf("Mundo") }
  var counter by remember { mutableIntStateOf(10) }

  Scaffold(modifier = Modifier.fillMaxSize()) { padding ->
    Column(
        modifier = Modifier.fillMaxSize().padding(padding).padding(24.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center,
    ) {
      Text(
          text = "Hello Rust + Compose",
          style = MaterialTheme.typography.headlineMedium,
          fontWeight = FontWeight.Bold,
      )
      Spacer(Modifier.height(8.dp))
      Text(
          text = "core en Rust • UI en Jetpack Compose",
          style = MaterialTheme.typography.bodyMedium,
          color = MaterialTheme.colorScheme.onSurfaceVariant,
      )
      Spacer(Modifier.height(32.dp))

      OutlinedTextField(
          value = name,
          onValueChange = { name = it },
          label = { Text("Tu nombre") },
          singleLine = true,
      )
      Spacer(Modifier.height(16.dp))
      Text(
          text = greet(name),
          style = MaterialTheme.typography.titleMedium,
          color = MaterialTheme.colorScheme.primary,
      )

      Spacer(Modifier.height(40.dp))

      Text(
          text = "fibonacci($counter) = ${fibonacci(counter.toUInt())}",
          style = MaterialTheme.typography.titleLarge,
          fontWeight = FontWeight.SemiBold,
      )
      Spacer(Modifier.height(12.dp))
      Button(onClick = { counter++ }) { Text("Calcular siguiente") }
    }
  }
}

@Preview(showBackground = true)
@Composable
fun HelloRustPreview() {
  RenamemeTheme { HelloRustScreen() }
}
