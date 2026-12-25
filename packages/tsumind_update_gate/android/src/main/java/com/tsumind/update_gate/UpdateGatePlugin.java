package com.tsumind.update_gate;

import android.content.Context;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.content.pm.Signature;
import android.os.Build;
import androidx.annotation.NonNull;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.List;

/** Vân tay SHA-256 (hex thường) của mọi chứng thư đang ký gói này. Chỉ đọc tại máy, không gọi mạng. */
public final class UpdateGatePlugin implements FlutterPlugin, MethodChannel.MethodCallHandler {
  private MethodChannel channel;
  private Context context;

  @Override
  public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
    context = binding.getApplicationContext();
    channel = new MethodChannel(binding.getBinaryMessenger(), "tsumind_update_gate");
    channel.setMethodCallHandler(this);
  }

  @Override
  public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
    channel.setMethodCallHandler(null);
  }

  @Override
  public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
    if (!call.method.equals("signers")) {
      result.notImplemented();
      return;
    }
    try {
      result.success(signers());
    } catch (Exception e) {
      result.error("signers", e.getClass().getSimpleName(), null);
    }
  }

  @SuppressWarnings("deprecation") // GET_SIGNATURES: cách duy nhất trước API 28
  private List<String> signers() throws Exception {
    PackageManager pm = context.getPackageManager();
    String name = context.getPackageName();
    Signature[] certs;
    if (Build.VERSION.SDK_INT >= 28) {
      PackageInfo p = pm.getPackageInfo(name, PackageManager.GET_SIGNING_CERTIFICATES);
      // Người ký hiện tại, không lấy lịch sử xoay khoá.
      certs = p.signingInfo == null ? null : p.signingInfo.getApkContentsSigners();
    } else {
      certs = pm.getPackageInfo(name, PackageManager.GET_SIGNATURES).signatures;
    }
    List<String> out = new ArrayList<>();
    if (certs == null) return out;
    for (Signature c : certs) {
      StringBuilder hex = new StringBuilder();
      for (byte b : MessageDigest.getInstance("SHA-256").digest(c.toByteArray())) {
        hex.append(String.format("%02x", b));
      }
      out.add(hex.toString());
    }
    return out;
  }
}
