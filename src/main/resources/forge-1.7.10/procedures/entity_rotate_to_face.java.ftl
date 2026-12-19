<#-- Turns the entity so that it faces the given position. -->
if (${input$entity} != null) {
	Entity _faceEntity = ${input$entity};
	double _faceDx = (${input$x}) - _faceEntity.posX;
	double _faceDy = (${input$y}) - (_faceEntity.posY + (double) _faceEntity.getEyeHeight());
	double _faceDz = (${input$z}) - _faceEntity.posZ;
	double _faceHorizontal = net.minecraft.util.MathHelper.sqrt_double(_faceDx * _faceDx + _faceDz * _faceDz);
	float _faceYaw = (float) (Math.atan2(_faceDz, _faceDx) * 180.0D / Math.PI) - 90.0F;
	float _facePitch = (float) (-(Math.atan2(_faceDy, _faceHorizontal) * 180.0D / Math.PI));
	_faceEntity.rotationYaw = _faceYaw;
	_faceEntity.rotationPitch = _facePitch;
	_faceEntity.prevRotationYaw = _faceYaw;
	_faceEntity.prevRotationPitch = _facePitch;
	if (_faceEntity instanceof EntityLivingBase) {
		EntityLivingBase _faceLiving = (EntityLivingBase) _faceEntity;
		_faceLiving.renderYawOffset = _faceYaw;
		_faceLiving.prevRenderYawOffset = _faceYaw;
		_faceLiving.rotationYawHead = _faceYaw;
		_faceLiving.prevRotationYawHead = _faceYaw;
	}
	if (_faceEntity instanceof EntityLiving) {
		((EntityLiving) _faceEntity).getLookHelper().setLookPosition(${input$x}, ${input$y}, ${input$z}, 30.0F, 30.0F);
	}
	if (_faceEntity instanceof EntityPlayerMP) {
		((EntityPlayerMP) _faceEntity).playerNetServerHandler.setPlayerLocation(_faceEntity.posX, _faceEntity.posY, _faceEntity.posZ, _faceYaw, _facePitch);
	}
}
