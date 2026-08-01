package com.example.tvapp

import android.os.Bundle
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import com.example.tvapp.databinding.ActivityMainBinding

/**
 * Minimal starting-point screen for an Android TV app.
 *
 * It's D-pad navigable out of the box (the button below takes focus on launch).
 * Replace this with your own UI — the surrounding scaffold (signing, CI, sideload
 * scripts) is what the template gives you.
 */
class MainActivity : AppCompatActivity() {

    private lateinit var binding: ActivityMainBinding

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)

        binding.button.setOnClickListener {
            Toast.makeText(this, R.string.button_toast, Toast.LENGTH_SHORT).show()
        }

        // Give the D-pad something focused to land on when the screen opens.
        binding.button.requestFocus()
    }
}
