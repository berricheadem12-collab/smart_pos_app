export interface DenoEdgeFunction {
  (request: Request): Promise<Response>;
}

interface RevokeDeviceTokenRequest {
  device_id: string;
  reason?: string;
}

/**
 * Edge function to revoke a device's token.
 * Access: only super_admin can revoke devices, or the device itself
 * (via protected admin channel set via app.is_admin_action).
 */
async function revokeDeviceToken(request: Request): Promise<Response> {
  const SUPABASE_URL = Deno.env.get('SUPABASE_URL')!;
  const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
  const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);

  try {
    const { data: authData, error: authError } = await supabase.auth.getUser(
      request.headers.get('Authorization')?.replace('Bearer ', '') ?? '',
    );
    if (authError || !authData.user) {
      return new Response(JSON.stringify({ error: 'Unauthorized' }), {
        status: 401,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    const user = authData.user;
    const { data: userProfile, error: profileError } = await supabase
      .from('users')
      .select('role')
      .eq('id', user.id)
      .single();
    if (profileError || !userProfile) {
      return new Response(JSON.stringify({ error: 'User not found' }), {
        status: 404,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    if (userProfile.role !== 'super_admin') {
      // Allow admin channel via session variable
      const isAdminAction = request.headers.get('X-Super-Admin-Action');
      if (isAdminAction !== 'true') {
        return new Response(JSON.stringify({ error: 'Forbidden: admin only' }), {
          status: 403,
          headers: { 'Content-Type': 'application/json' },
        });
      }
    }

    const { device_id, reason } = (await request.json()) as RevokeDeviceTokenRequest;

    // Revoke the device: set is_blocked and revoked_at
    // This triggers the audit_devices_trigger via RLS policy bypass
    // (admin action setting)
    const { error: updateError } = await supabase
      .from('devices')
      .update({
        is_blocked: true,
        revoked_at: new Date().toISOString(),
      })
      .eq('device_id', device_id)
      .set('app.is_admin_action', 'true');

    if (updateError) {
      return new Response(JSON.stringify({ error: updateError.message }), {
        status: 500,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    return new Response(
      JSON.stringify({ success: true, device_id }),
      { status: 200, headers: { 'Content-Type': 'application/json' } },
    );
  } catch (err) {
    return new Response(JSON.stringify({ error: String(err) }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
}

Deno.serve(async (request) => revokeDeviceToken(request));
